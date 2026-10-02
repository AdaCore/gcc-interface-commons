# The environments this file is included in do not define objdir in a way
# that's convenient for us, but the current directory is always
# $(objdir)/ada/tools, so we recover objdir like so:
objdir := ../..

include $(srcdir)/ada/gcc-interface/gnatcov.mk

# libgnat is already linked by default with gprbuild so we cannot pass it as a
# linker argument.
FILTERED_LIBS := $(filter-out $(LIBGNAT), $(TOOLS_LIBS))

# This is a list of the tools whose main subprogram's source file basename is
# the tool name, i.e. all tools except gnat that comes from gnatcmd.adb.
most-tools := gnatmake gnatlink gnatchop gnatkr gnatls gnatprep \
  gnatname gnatclean

ifneq ($(filter cygwin32% mingw32% pe,$(target_os)),)
most-tools += gnatdll
endif

# One single gprbuild command with every main which has the drawback to build every main when only one is asked
# but on the other hand it avoids data race issues with multiple gprbuild commands.
most-tools-gprbuild: ../stamp-tools $(gnatcov-instrument)
	$(gprbuild_for_cov_command) $(most-tools:=.adb) gnatcmd.adb \
	  -cargs $(ALL_ADAFLAGS) $(ADA_INCLUDES) \
	  -bargs $(ADA_INCLUDES) \
	  -largs $(call absolute-link-args, $(FILTERED_LIBS) $(TOOLS1_LIBS) $(ALL_CFLAGS) $(LDFLAGS))

.PHONY: most-tools-gprbuild
$(foreach tool,$(most-tools) gnat,../../$(tool)$(exeext)): most-tools-gprbuild

cmn-tools := gnatchop gnat gnatkr gnatls gnatprep gnatname gnatclean

common-tools: $(foreach tool,$(cmn-tools),../../$(tool)$(exeext))
