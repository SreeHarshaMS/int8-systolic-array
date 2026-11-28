# klayout -zz -r klayout_render.py -rd def=<def> -rd lef=<lef> -rd out=<png> -rd w=2000
import pya
d = globals()["def"]
opt = pya.LoadLayoutOptions()
cfg = opt.lefdef_config
cfg.lef_files = [lef]
cfg.produce_cell_outlines = True
view = pya.LayoutView()
view.set_config("background-color", "#000000")
view.set_config("grid-visible", "false")
view.set_config("text-visible", "false")
view.load_layout(d, opt, True)
view.max_hier()
view.add_missing_layers()
view.zoom_fit()
W = int(w)
bb = view.box()
H = int(W * bb.height() / bb.width())
view.save_image(out, W, H)
print("saved", out, W, H)
