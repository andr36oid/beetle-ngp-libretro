LOCAL_PATH := $(call my-dir)

CORE_DIR := $(LOCAL_PATH)/..

DEBUG                    := 0
FRONTEND_SUPPORTS_RGB565 := 1
NEED_BPP                 := 16
NEED_BLIP                := 1
IS_X86                   := 0
LOAD_FROM_MEMORY         := 1
FLAGS                    :=

ifeq ($(TARGET_ARCH),x86)
  IS_X86 := 1
endif

include $(CORE_DIR)/Makefile.common

COREFLAGS := -funroll-loops $(INCFLAGS) -DMEDNAFEN_VERSION_NUMERIC=926 -D__LIBRETRO__ -DINLINE="inline" $(FLAGS)
COREFLAGS += -DWANT_NGP_EMU

GIT_VERSION := " $(shell git rev-parse --short HEAD || echo unknown)"
ifneq ($(GIT_VERSION)," unknown")
  COREFLAGS += -DGIT_VERSION=\"$(GIT_VERSION)\"
endif

ifeq ($(LOAD_FROM_MEMORY),1)
   COREFLAGS += -DLOAD_FROM_MEMORY
endif

include $(CLEAR_VARS)
LOCAL_MODULE       := retro
LOCAL_SRC_FILES    := $(SOURCES_CXX) $(SOURCES_C)
LOCAL_CFLAGS       := $(COREFLAGS)
LOCAL_CXXFLAGS     := $(COREFLAGS)
LOCAL_LDFLAGS      := -Wl,-version-script=$(CORE_DIR)/link.T,-z,max-page-size=16384
LOCAL_CPP_FEATURES := exceptions

ifeq ($(A35),1)
  ifeq ($(TARGET_ARCH_ABI),arm64-v8a)
    # Make the stripped ELF independent of the checkout path.
    LOCAL_CFLAGS += -ffile-prefix-map=$(abspath $(LOCAL_PATH)/..)=/mednafen_ngp
    LOCAL_LDFLAGS += -Wl,--strip-all
    LOCAL_CFLAGS += -mcpu=cortex-a35 -mno-outline-atomics
    # NDK r27c IR profile from later gameplay in the replay set.
    LOCAL_CFLAGS += -fprofile-use=$(LOCAL_PATH)/a35.profdata -mllvm -static-func-full-module-prefix=false
    LOCAL_CFLAGS += -flto=thin
    LOCAL_LDFLAGS += -flto=thin -Wl,--thinlto-jobs=12
  endif
endif

include $(BUILD_SHARED_LIBRARY)
