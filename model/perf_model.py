#!/usr/bin/env python3
"""
perf_model.py -- cycle-level performance model of the N x N INT8
output-stationary systolic array (sa_top) on CNN workloads.

Mapping (one layer = one GEMM, im2col):
    C[M x Cout] = A[M x K] * B[K x Cout]
    M    = output pixels (H_out * W_out * batch)
    K    = C_in * kh * kw          (per group)
    Cout = output channels         (per group)
  The array computes one N x N output tile per "tile slot"; a tile slot
  takes max(K, N) cycles (RTL initiation interval) and tiles are issued
  back-to-back, so
      cycles(layer) = n_tiles * max(K, N) + (K + 2N - 1 + PIPE) - max(K, N)
  where the last term is the pipeline fill/drain of the final tile and
  PIPE = OUT_PIPE + MAC_PIPE of the implemented configuration.
  Depthwise convolutions are mapped one channel (group) at a time
  (Cout = 1 per group), which is the worst case for an output-stationary
  array and is reported as such.

Assumptions (stated in the report):
  * operands are always available (ideal on-chip buffers / bandwidth),
  * batch = 1, INT8 operands, 32-bit accumulation, no sparsity skipping,
  * pooling / activation / residual adds are not executed on the array.

F_HZ holds the measured post-route (or post-synthesis) Fmax per array
size -- edit it after running the Cadence flow.
"""
import csv
import math
import os
import sys

# ---------------------------------------------------------------------------
# Measured clock frequencies (Hz).  Filled from results_cadence/ (see RUN_LOG)
F_HZ = {
    4:  526.3e6,     # Genus, optimised, SS corner (results_cadence/genus/opt/best_N4.txt)
    8:  526.3e6,     # Genus, optimised, SS corner
    16: 476.2e6,     # Genus SS; post-route Innovus 476.4 MHz
    32: 476.2e6,     # Genus, single run at 2.10 ns (timing met)
}
PIPE = 1          # OUT_PIPE + MAC_PIPE of the configuration in F_HZ (optimised: MAC_PIPE)
# ---------------------------------------------------------------------------


def conv(name, cin, cout, k, stride, pad, hin, groups=1):
    hout = (hin + 2 * pad - k) // stride + 1
    return dict(name=name, cin=cin, cout=cout, k=k, stride=stride, pad=pad,
                hin=hin, hout=hout, groups=groups)


def fc(name, fin, fout):
    return dict(name=name, cin=fin, cout=fout, k=1, stride=1, pad=0,
                hin=1, hout=1, groups=1)


def alexnet():
    # torchvision AlexNet (single tower), 224x224 input
    L = [conv("conv1", 3, 64, 11, 4, 2, 224)]
    L.append(conv("conv2", 64, 192, 5, 1, 2, 27))
    L.append(conv("conv3", 192, 384, 3, 1, 1, 13))
    L.append(conv("conv4", 384, 256, 3, 1, 1, 13))
    L.append(conv("conv5", 256, 256, 3, 1, 1, 13))
    L += [fc("fc6", 9216, 4096), fc("fc7", 4096, 4096), fc("fc8", 4096, 1000)]
    return L


def vgg16():
    cfg = [(3, 64, 224), (64, 64, 224), (64, 128, 112), (128, 128, 112),
           (128, 256, 56), (256, 256, 56), (256, 256, 56),
           (256, 512, 28), (512, 512, 28), (512, 512, 28),
           (512, 512, 14), (512, 512, 14), (512, 512, 14)]
    L = [conv(f"conv{i+1}", ci, co, 3, 1, 1, h) for i, (ci, co, h) in enumerate(cfg)]
    L += [fc("fc6", 25088, 4096), fc("fc7", 4096, 4096), fc("fc8", 4096, 1000)]
    return L


def resnet50():
    # torchvision ResNet-50 (v1.5: stride on the 3x3 conv)
    L = [conv("conv1", 3, 64, 7, 2, 3, 224)]
    h, cin = 56, 64
    for s, (blocks, width) in enumerate([(3, 64), (4, 128), (6, 256), (3, 512)]):
        for b in range(blocks):
            stride = 2 if (b == 0 and s > 0) else 1
            p = f"l{s+1}.{b}"
            L.append(conv(p + ".c1", cin, width, 1, 1, 0, h))
            L.append(conv(p + ".c2", width, width, 3, stride, 1, h))
            ho = L[-1]["hout"]
            L.append(conv(p + ".c3", width, width * 4, 1, 1, 0, ho))
            if b == 0:
                L.append(conv(p + ".ds", cin, width * 4, 1, stride, 0, h))
            cin, h = width * 4, ho
    L.append(fc("fc", 2048, 1000))
    return L


def mobilenet_v1():
    L = [conv("conv1", 3, 32, 3, 2, 1, 224)]
    cfg = [(32, 64, 1), (64, 128, 2), (128, 128, 1), (128, 256, 2), (256, 256, 1),
           (256, 512, 2)] + [(512, 512, 1)] * 5 + [(512, 1024, 2), (1024, 1024, 1)]
    h = 112
    for i, (ci, co, s) in enumerate(cfg):
        L.append(conv(f"dw{i+1}", ci, ci, 3, s, 1, h, groups=ci))
        h = L[-1]["hout"]
        L.append(conv(f"pw{i+1}", ci, co, 1, 1, 0, h))
    L.append(fc("fc", 1024, 1000))
    return L


NETS = {"AlexNet": alexnet, "VGG-16": vgg16, "ResNet-50": resnet50,
        "MobileNet-V1": mobilenet_v1}


def layer_cycles(l, N, pipe):
    g = l["groups"]
    M = l["hout"] * l["hout"]
    K = (l["cin"] // g) * l["k"] * l["k"]
    co = l["cout"] // g
    tiles = g * math.ceil(M / N) * math.ceil(co / N)
    ii = max(K, N)
    cyc = tiles * ii + (K + 2 * N - 1 + pipe) - ii
    macs = g * M * K * co
    return cyc, macs


def evaluate(N, f_hz, pipe=PIPE):
    rows = []
    for net, fn in NETS.items():
        tc = tm = 0
        for l in fn():
            c, m = layer_cycles(l, N, pipe)
            tc += c
            tm += m
        t = tc / f_hz
        rows.append(dict(net=net, N=N, f_mhz=f_hz / 1e6, gmac=tm / 1e9,
                         cycles=tc, latency_ms=t * 1e3,
                         gops=2 * tm / t / 1e9,
                         peak_gops=2 * N * N * f_hz / 1e9,
                         util=tm / (tc * N * N),
                         fps=1.0 / t))
    return rows


def main():
    out = sys.argv[1] if len(sys.argv) > 1 else "results_cadence/model"
    os.makedirs(out, exist_ok=True)
    missing = [n for n, f in F_HZ.items() if f is None]
    if missing:
        print(f"F_HZ not set for N={missing}; using 100 MHz placeholder for those")
    allrows = []
    for N, f in F_HZ.items():
        allrows += evaluate(N, f if f else 100e6)
    keys = list(allrows[0].keys())
    with open(os.path.join(out, "perf_model.csv"), "w", newline="") as fh:
        w = csv.DictWriter(fh, fieldnames=keys)
        w.writeheader()
        w.writerows(allrows)
    print(f"{'net':13s} {'N':>3s} {'MHz':>7s} {'GMAC':>6s} {'lat(ms)':>9s} "
          f"{'GOPS':>8s} {'peak':>8s} {'util':>6s} {'fps':>8s}")
    for r in allrows:
        print(f"{r['net']:13s} {r['N']:3d} {r['f_mhz']:7.1f} {r['gmac']:6.3f} "
              f"{r['latency_ms']:9.3f} {r['gops']:8.2f} {r['peak_gops']:8.2f} "
              f"{100*r['util']:5.1f}% {r['fps']:8.2f}")


if __name__ == "__main__":
    main()
