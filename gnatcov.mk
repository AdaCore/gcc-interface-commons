$(objdir)/ada/gnatcov-rts:
	$(GNATCOV) setup --prefix=$@

gnatcov_env_prefix := \
	GPR_PROJECT_PATH=$$GPR_PROJECT_PATH:$(objdir)/ada/gnatcov-rts/share/gpr

# We approximate "the instrumented source files are present" with "the instrumented
# gnat1drv.adb is present".
gnatcov-instrument := $(objdir)/ada/gnat2-gnatcov-instr/gnat1drv.adb

# Note that the abspath and realpath functions from GNU make cannot be used
# here at the time of writing. That's because they're not available in GNU
# make 3.80, which we must support.
absolute-objdir := $(shell realpath $(objdir))

gpr-args := -P $(srcdir)/ada/gnat2.gpr -XBuild_Dir=$(absolute-objdir)/ada

$(gnatcov-instrument): $(objdir)/ada/gnatcov-rts
	$(gnatcov_env_prefix) $(GNATCOV) instrument $(gpr-args) --level=stmt

gprbuild_for_cov_command := \
	$(gnatcov_env_prefix) $(GPRBUILD) $(gpr-args) --src-subdirs=gnatcov-instr \
	--implicit-with=gnatcov_rts.gpr
