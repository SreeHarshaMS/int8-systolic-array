# Comparison with published systolic-array accelerators

n/s = not stated in the source; † = derived by us from stated values (peak TOPS = 2 × MACs × f; TOPS/W = TOPS / P; TOPS/mm² = TOPS / A).

Normalisation to 45 nm (s = L/45): f·s, A/s², TOPS·s, TOPS/W·s, TOPS/mm²·s³ (constant-field scaling, V held constant).

| Design | Node | Precision | Array | f (MHz) | Area (mm²) | Power (W) | TOPS | TOPS/W | TOPS/mm² | TOPS/W @45 | TOPS/mm² @45 | Utilisation | Level |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| Google TPU v1 | 28 nm | INT8 | 256x256 (65,536 MACs) | 700 | n/s | 40 | 92 | 2.3† | n/s | 1.43† | n/s | 23% mean useful MACs (6.3%-78.2% over 6 apps), Table 3 row 2; 21.4 TOPS mean achieved (row 9) | silicon (production) |
| Eyeriss (v1) | 65 nm | 16-bit fixed | 168 PEs (12x14) | 200 | n/s | 0.278 | n/s | n/s | n/s | n/s | n/s | AlexNet CONV: 34.7 inference/s, 124.8 inference/J (batch 4) - JETCAS'19 Table VII | silicon (test chip) |
| Eyeriss v2 | 65 nm | INT8 (20-bit psum) | 192 PEs, 384 MACs | 200 | n/s | n/s | 0.154 | 0.253 | n/s | 0.366 | n/s | PE utilisation 100% AlexNet, 91.5% MobileNet (Table VI) | post-layout (worst PVT corner) |
| Gemmini (16x16) | 22 nm | Int (8-bit inputs) | 16x16 (256 PEs) | 1000 | 0.116 | n/s | 0.512† | n/s | 4.41† | n/s | 0.515† | not stated | post-layout (array area) |
| DiP (64x64) | 22 nm | INT8 | 64x64 | 1000 | 1.01 | 0.858 | 8.19 | 9.55 | 8.19 | 4.67 | 0.957 | not stated (analytical: full PE utilisation after N cycles) | post-layout (core, post-PnR) |
| DiP (16x16) | 22 nm | INT8 | 16x16 | 1000 | 0.0654 | 0.0536 | 0.512† | 9.55† | 7.83† | 4.67† | 0.915† | not stated | post-layout (core, post-PnR) |
| TPU-like WS baseline (16x16, in DiP paper) | 22 nm | INT8 | 16x16 | 1000 | 0.0712 | 0.0643 | 0.512† | 7.97† | 7.19† | 3.9† | 0.84† | not stated | post-layout (core, post-PnR) |
| ADiP (64x64, 8bx8b mode) | 22 nm | INT8 (8bx8b; also 8bx4b, 8bx2b) | 64x64 | 1000 | 1.32 | 1.45 | 8.19 | 5.64 | 6.2 | 2.76 | 0.724 | not stated | post-layout (core, post-PnR) |
| SC systolic array (Zhu et al.) | 28 nm | stochastic (SC-binary hybrid) | n/s | n/s | n/s | n/s | n/s | n/s | n/s | n/s | n/s | abstract: 2.7x area efficiency and 3.4x energy efficiency vs. its binary counterpart; synthesized in TSMC 28 nm | synthesis |
| This work, baseline 8x8 | 45 nm | INT8 (32-b acc) | 8x8 | 433.5 | 0.142 | 0.121 | 0.0555 | 0.451 | 0.392 | 0.451 | 0.392 | 100 % steady state when K >= N (II = max(K,N)); CNN workloads: see Sec. 7.3 | post-route (Innovus), SS 1.08 V/125 C timing, TT 1.2 V/25 C power |
| This work, baseline 16x16 | 45 nm | INT8 (32-b acc) | 16x16 | 396.5 | 0.509 | 0.369 | 0.203 | 0.544 | 0.399 | 0.544 | 0.399 | 100 % steady state when K >= N (II = max(K,N)); CNN workloads: see Sec. 7.3 | post-route (Innovus), SS 1.08 V/125 C timing, TT 1.2 V/25 C power |
| This work, baseline 32x32 | 45 nm | INT8 (32-b acc) | 32x32 | 333.3 | 1.81 | 1.69 | 0.683 | 0.405 | 0.377 | 0.405 | 0.377 | 100 % steady state when K >= N (II = max(K,N)); CNN workloads: see Sec. 7.3 | post-synthesis (Genus), SS 1.08 V/125 C timing, TT 1.2 V/25 C power |
| This work, optimised 8x8 | 45 nm | INT8 (32-b acc) | 8x8 | 526 | 0.119 | 0.107 | 0.0673 | 0.631 | 0.566 | 0.631 | 0.566 | 100 % steady state when K >= N (II = max(K,N)); CNN workloads: see Sec. 7.3 | post-route (Innovus), SS 1.08 V/125 C timing, TT 1.2 V/25 C power |
| This work, optimised 16x16 | 45 nm | INT8 (32-b acc) | 16x16 | 476.4 | 0.438 | 0.319 | 0.244 | 0.764 | 0.557 | 0.764 | 0.557 | 100 % steady state when K >= N (II = max(K,N)); CNN workloads: see Sec. 7.3 | post-route (Innovus), SS 1.08 V/125 C timing, TT 1.2 V/25 C power |
| This work, optimised 32x32 | 45 nm | INT8 (32-b acc) | 32x32 | 476.2 | 2.15 | 2.89 | 0.975 | 0.337 | 0.454 | 0.337 | 0.454 | 100 % steady state when K >= N (II = max(K,N)); CNN workloads: see Sec. 7.3 | post-synthesis (Genus), SS 1.08 V/125 C timing, TT 1.2 V/25 C power |

## References

- **Google TPU v1** — N. P. Jouppi et al., "In-Datacenter Performance Analysis of a Tensor Processing Unit," in Proc. 44th ISCA, Toronto, Canada, Jun. 2017 (arXiv:1704.04760). (values from: Table 2, Table 3, Fig. 2)
- **Eyeriss (v1)** — Y.-H. Chen, T. Krishna, J. Emer, V. Sze, "Eyeriss: An Energy-Efficient Reconfigurable Accelerator for Deep Convolutional Neural Networks," IEEE JSSC, vol. 52, no. 1, pp. 127-138, Jan. 2017. Values as tabulated in Y.-H. Chen et al., IEEE JETCAS 2019, Table VII, and the Eyeriss project page (eyeriss.mit.edu). (values from: JETCAS'19 Table VII; eyeriss.mit.edu)
- **Eyeriss v2** — Y.-H. Chen, T.-J. Yang, J. Emer, V. Sze, "Eyeriss v2: A Flexible Accelerator for Emerging Deep Neural Networks on Mobile Devices," IEEE J. Emerging and Selected Topics in Circuits and Systems (JETCAS), 2019 (arXiv:1807.07928). (values from: Table IV, Table VI)
- **Gemmini (16x16)** — H. Genc et al., "Gemmini: Enabling Systematic Deep-Learning Architecture Evaluation via Full-Stack Integration," in Proc. Design Automation Conference (DAC), 2021 (arXiv:1911.09925v3). (values from: Fig. 3, Fig. 6a, Sec. IV)
- **DiP (64x64)** — A. J. Abdelmaksoud, S. Agwa, T. Prodromakis, "DiP: A Scalable, Energy-Efficient Systolic Array for Matrix Multiplication Acceleration," IEEE TCAS-I, 2025, doi:10.1109/TCSI.2025.3591960 (arXiv:2412.09709v3). (values from: Table I, Table III)
- **ADiP (64x64, 8bx8b mode)** — A. J. Abdelmaksoud, C. Sestito, S. Wang, T. Prodromakis, "ADiP: Adaptive Precision Systolic Array for Matrix Multiplication Acceleration," arXiv:2510.10623v2, Dec. 2025 (submitted to IEEE). (values from: Table II, Sec. IV-C)
- **SC systolic array (Zhu et al.)** — J. Zhu, J. Wu, Z. Yang, Y. Jiang, Y. Chen, "An Area and Energy-Efficient Systolic Array Accelerator Architecture for Deep Neural Networks Using Stochastic Computing," IEEE TVLSI, vol. 33, no. 6, pp. 1582-1595, Jun. 2025, doi:10.1109/TVLSI.2025.3550786. (values from: abstract (Semantic Scholar / IEEE))
