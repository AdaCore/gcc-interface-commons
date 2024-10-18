# The environments this file is included in do not define objdir in a way
# that's convenient for us, but the current directory is always
# $(objdir)/ada/tools, so we recover objdir like so:
objdir := ../..

include $(srcdir)/ada/gcc-interface/gnatcov.mk

# libgnat is already linked by default with gprbuild so we cannot pass it as a
# linker arguments.
FILTERED_LIBS := $(filter-out $(LIBGNAT), $(TOOLS_LIBS))

# This is a list of the tools whose main subprogram's source file basename is
# the tool name, i.e. all tools except gnat that comes from gnatcmd.adb.
most-tools := gnatmake gnatlink gnatchop gnatkr gnatls gnatprep \
  gnatname gnatclean gnatdll

# The following definition is meant to be used as a make function.
# The first argument must be the basename of a tool's executable. The second
# argument must be the name of the source file containing the tool's main
# subprogram.
define tool-rule

../../$(1)$(exeext): ../stamp-tools $(gnatcov-instrument)
	$(gprbuild_for_cov_command) $(2) \
	  -cargs $(ALL_ADAFLAGS) $(ADA_INCLUDES) \
	  -bargs $(ADA_INCLUDES) \
	  -largs $(FILTERED_LIBS) $(TOOLS1_LIBS) $(ALL_CFLAGS)

endef

$(foreach tool,$(most-tools),$(eval $(call tool-rule,$(tool),$(tool).adb)))

# The main subprogram of the gnat tool is in gnatcmd.adb
$(eval $(call tool-rule,gnat,gnatcmd.adb))

cmn-tools := gnatchop gnat gnatkr gnatls gnatprep gnatname gnatclean

common-tools: $(foreach tool,$(cmn-tools),../../$(tool)$(exeext))
