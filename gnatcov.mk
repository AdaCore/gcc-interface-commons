# We approximate "the instrumented source files are present" with "the instrumented
# gnat1drv.adb is present".
gnatcov-instrument := $(objdir)/ada/gnat2-gnatcov-instr/gnat1drv.adb

# Note that the abspath and realpath functions from GNU make cannot be used
# here at the time of writing. That's because they're not available in GNU
# make 3.80, which we must support.
portable-realpath = $(shell realpath $(1))
absolute-objdir := $(call portable-realpath, $(objdir))

gpr-args := -P $(srcdir)/ada/gnat2.gpr -XBuild_Dir=$(absolute-objdir)/ada

# Helper to get absolute paths for -largs
# -L?*: -L<path>: make absolute append to -L.
# -*: options: keep unchanged.
# *: relative path: make absolute.

# Use define so that # is not interpreted as a comment with Make 3.80
define absolute-link-args
$(shell for arg in $(1); do \
  case "$$arg" in \
    (-L?*)    printf '%s\n' "-L$$(realpath "$${arg#-L}")" ;; \
    (-*)      printf '%s\n' "$$arg" ;; \
    (*)       realpath "$$arg" ;; \
  esac; \
done)
endef

$(gnatcov-instrument):
	$(GNATCOV) instrument $(gpr-args) --level=stmt

gprbuild_for_cov_command := \
	$(GPRBUILD) $(gpr-args) --src-subdirs=gnatcov-instr \
	--implicit-with=gnatcov_rts.gpr
