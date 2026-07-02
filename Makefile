# ============================================================================
# S626 SDK 交叉编译 Makefile
# 编译器: aarch64-mix410-linux-gcc (GCC 10.3.0, glibc-2.31)
# 目标架构: ARM Cortex-A 64-bit (aarch64/ARMv8-A)
# 编译主机: Ubuntu 18.04 x86_64
#
# 用法:
#   make all        - 编译所有库（默认）
#   make openssl    - 仅编译 OpenSSL
#   make libosip2   - 仅编译 libosip2
#   make libmnl     - 仅编译 libmnl
#   make libexosip2 - 仅编译 libeXosip2（自动编译依赖）
#   make mxml       - 仅编译 mxml
#   make clean      - 删除编译输出
#   make distclean  - 删除编译输出 + 解压后的源码目录
# ============================================================================

# === 交叉编译工具链 ===
CROSS_COMPILE := aarch64-mix410-linux-
CC            := $(CROSS_COMPILE)gcc
CXX           := $(CROSS_COMPILE)g++
AR            := $(CROSS_COMPILE)ar
RANLIB        := $(CROSS_COMPILE)ranlib
STRIP         := $(CROSS_COMPILE)strip
HOST          := aarch64-mix410-linux

# 工具链路径（确认 PATH 中已包含）
#TOOLCHAIN_PATH := /opt/linux/x86-arm/aarch64-mix410-linux/bin
#export PATH := $(TOOLCHAIN_PATH):$(PATH)

# === 目录配置 ===
TOPDIR   := $(shell pwd)
BUILDDIR := $(TOPDIR)/build
SRCDIR   := $(TOPDIR)

# 源码包名称
OPENSSL_TARBALL    := openssl-1.1.1q.tar.gz
LIBOSIP2_TARBALL   := libosip2-5.3.0.tar.gz
LIBMNL_TARBALL     := libmnl-1.0.5.tar.bz2
LIBEXOSIP2_TARBALL := libexosip2-5.3.0.tar.gz
MXML_TARBALL      := mxml-3.1.tar.gz

# 解压后的源码目录名
OPENSSL_SRCDIR    := openssl-1.1.1q
LIBOSIP2_SRCDIR   := libosip2-5.3.0
LIBMNL_SRCDIR     := libmnl-1.0.5
LIBEXOSIP2_SRCDIR := libexosip2-5.3.0
MXML_SRCDIR       := mxml-3.1

# 安装目标前缀
OPENSSL_PREFIX    := $(BUILDDIR)/openssl
LIBOSIP2_PREFIX   := $(BUILDDIR)/libosip2
LIBMNL_PREFIX     := $(BUILDDIR)/libmnl
LIBEXOSIP2_PREFIX := $(BUILDDIR)/libexosip2
MXML_PREFIX       := $(BUILDDIR)/mxml

# === 通用编译选项 ===
BASE_CFLAGS   := -O2 -fPIC
BASE_CXXFLAGS := -O2 -fPIC
JOBS          := $(shell nproc 2>/dev/null || echo 4)

# 确保输出目录存在
$(BUILDDIR):
	mkdir -p $(BUILDDIR)

# ============================================================================
# 顶层目标
# ============================================================================
.PHONY: all openssl libosip2 libmnl libexosip2 mxml
.PHONY: clean distclean help

all: openssl libosip2 libmnl libexosip2 mxml
	@echo ""
	@echo "========================================"
	@echo "  所有库编译完成!"
	@echo "  输出目录: $(BUILDDIR)"
	@echo "========================================"

# ============================================================================
# 1. OpenSSL 1.1.1q
# ============================================================================
$(SRCDIR)/$(OPENSSL_SRCDIR):
	@echo ">>> 解压 $(OPENSSL_TARBALL) ..."
	tar -xzf $(SRCDIR)/$(OPENSSL_TARBALL) -C $(SRCDIR)

openssl: $(BUILDDIR) $(SRCDIR)/$(OPENSSL_SRCDIR)
	@echo "=========================================="
	@echo "  编译 OpenSSL 1.1.1q"
	@echo "=========================================="
	cd $(SRCDIR)/$(OPENSSL_SRCDIR) && \
	./Configure linux-aarch64 \
		no-asm \
		shared \
		--cross-compile-prefix=$(CROSS_COMPILE) \
		--prefix=$(OPENSSL_PREFIX) \
		--openssldir=$(OPENSSL_PREFIX)/ssl
	cd $(SRCDIR)/$(OPENSSL_SRCDIR) && \
	make -j$(JOBS)
	cd $(SRCDIR)/$(OPENSSL_SRCDIR) && \
	make install_sw
	@echo ">>> OpenSSL 编译完成: $(OPENSSL_PREFIX)"

# ============================================================================
# 2. libosip2 5.3.0  (SIP协议栈)
# ============================================================================
$(SRCDIR)/$(LIBOSIP2_SRCDIR):
	@echo ">>> 解压 $(LIBOSIP2_TARBALL) ..."
	tar -xzf $(SRCDIR)/$(LIBOSIP2_TARBALL) -C $(SRCDIR)

libosip2: $(BUILDDIR) $(SRCDIR)/$(LIBOSIP2_SRCDIR)
	@echo "=========================================="
	@echo "  编译 libosip2 5.3.0"
	@echo "=========================================="
	cd $(SRCDIR)/$(LIBOSIP2_SRCDIR) && \
	./configure \
		--host=$(HOST) \
		--prefix=$(LIBOSIP2_PREFIX) \
		--disable-static \
		--enable-shared \
		--disable-trace \
		--disable-debug \
		CC=$(CC) \
		AR=$(AR) \
		RANLIB=$(RANLIB)
	cd $(SRCDIR)/$(LIBOSIP2_SRCDIR) && \
	make -j$(JOBS)
	cd $(SRCDIR)/$(LIBOSIP2_SRCDIR) && \
	make install
	@echo ">>> libosip2 编译完成: $(LIBOSIP2_PREFIX)"

# ============================================================================
# 3. libmnl 1.0.5  (Netlink最小库)
# ============================================================================
$(SRCDIR)/$(LIBMNL_SRCDIR):
	@echo ">>> 解压 $(LIBMNL_TARBALL) ..."
	tar -xjf $(SRCDIR)/$(LIBMNL_TARBALL) -C $(SRCDIR)

libmnl: $(BUILDDIR) $(SRCDIR)/$(LIBMNL_SRCDIR)
	@echo "=========================================="
	@echo "  编译 libmnl 1.0.5"
	@echo "=========================================="
	cd $(SRCDIR)/$(LIBMNL_SRCDIR) && \
	./configure \
		--host=$(HOST) \
		--prefix=$(LIBMNL_PREFIX) \
		--disable-static \
		--enable-shared \
		CC=$(CC) \
		AR=$(AR) \
		RANLIB=$(RANLIB)
	cd $(SRCDIR)/$(LIBMNL_SRCDIR) && \
	make -j$(JOBS)
	cd $(SRCDIR)/$(LIBMNL_SRCDIR) && \
	make install
	@echo ">>> libmnl 编译完成: $(LIBMNL_PREFIX)"

# ============================================================================
# 4. libeXosip2 5.3.0  (SIP高级封装库，依赖libosip2 + OpenSSL)
# ============================================================================
$(SRCDIR)/$(LIBEXOSIP2_SRCDIR):
	@echo ">>> 解压 $(LIBEXOSIP2_TARBALL) ..."
	tar -xzf $(SRCDIR)/$(LIBEXOSIP2_TARBALL) -C $(SRCDIR)

libexosip2: openssl libosip2 $(BUILDDIR) $(SRCDIR)/$(LIBEXOSIP2_SRCDIR)
	@echo "=========================================="
	@echo "  编译 libeXosip2 5.3.0"
	@echo "=========================================="
	cd $(SRCDIR)/$(LIBEXOSIP2_SRCDIR) && \
	PKG_CONFIG_PATH="" \
	OSIP_CFLAGS="-I$(LIBOSIP2_PREFIX)/include" \
	OSIP_LIBS="-L$(LIBOSIP2_PREFIX)/lib -losip2 -losipparser2" \
	OPENSSL_CFLAGS="-I$(OPENSSL_PREFIX)/include" \
	OPENSSL_LIBS="-L$(OPENSSL_PREFIX)/lib -lssl -lcrypto" \
	./configure \
		--host=$(HOST) \
		--prefix=$(LIBEXOSIP2_PREFIX) \
		--disable-static \
		--enable-shared \
		--disable-tools \
		CC=$(CC) \
		AR=$(AR) \
		RANLIB=$(RANLIB) \
		CFLAGS="$(BASE_CFLAGS) -I$(LIBOSIP2_PREFIX)/include -I$(OPENSSL_PREFIX)/include" \
		LDFLAGS="-L$(LIBOSIP2_PREFIX)/lib -L$(OPENSSL_PREFIX)/lib" \
		LIBS="-losip2 -losipparser2 -lssl -lcrypto -lpthread -ldl"
	cd $(SRCDIR)/$(LIBEXOSIP2_SRCDIR) && \
	make -j$(JOBS)
	cd $(SRCDIR)/$(LIBEXOSIP2_SRCDIR) && \
	make install
	@echo ">>> libeXosip2 编译完成: $(LIBEXOSIP2_PREFIX)"

# ============================================================================
# 5. mxml 3.1  (Mini-XML 轻量级XML解析库)
# ============================================================================
$(SRCDIR)/$(MXML_SRCDIR):
	@echo ">>> 解压 $(MXML_TARBALL) ..."
	tar -xzf $(SRCDIR)/$(MXML_TARBALL) -C $(SRCDIR)

mxml: $(BUILDDIR) $(SRCDIR)/$(MXML_SRCDIR)
	@echo "=========================================="
	@echo "  编译 mxml 3.1"
	@echo "=========================================="
	cd $(SRCDIR)/$(MXML_SRCDIR) && \
	./configure \
		--host=$(HOST) \
		--prefix=$(MXML_PREFIX) \
		--disable-static \
		--enable-shared \
		CC=$(CC) \
		AR=$(AR) \
		RANLIB=$(RANLIB)
	cd $(SRCDIR)/$(MXML_SRCDIR) && \
	make -j$(JOBS)
	cd $(SRCDIR)/$(MXML_SRCDIR) && \
	make install
	@echo ">>> mxml 编译完成: $(MXML_PREFIX)"

# ============================================================================
# 辅助目标
# ============================================================================
help:
	@echo "============================================================"
	@echo " S626 SDK 交叉编译 Makefile 帮助"
	@echo "============================================================"
	@echo " 目标架构: ARM Cortex-A 64-bit (aarch64-mix410-linux)"
	@echo " 编译器:    $(CC)"
	@echo " 工具链:    $(TOOLCHAIN_PATH)"
	@echo ""
	@echo " 可用目标:"
	@echo "   make [all]       - 按顺序编译全部5个库"
	@echo "   make openssl     - 编译 OpenSSL 1.1.1q"
	@echo "   make libosip2    - 编译 libosip2 5.3.0"
	@echo "   make libmnl      - 编译 libmnl 1.0.5"
	@echo "   make libexosip2  - 编译 libeXosip2 5.3.0 (自动编译其依赖)"
	@echo "   make mxml        - 编译 mxml 3.1"
	@echo "   make clean       - 删除 build/ 目录 (编译输出)"
	@echo "   make distclean   - 删除 build/ + 解压的源码目录"
	@echo "   make help        - 显示此帮助"
	@echo ""
	@echo " 编译输出: $(BUILDDIR)"
	@echo "============================================================"

clean:
	@echo ">>> 清理编译输出 (build/) ..."
	rm -rf $(BUILDDIR)
	@echo ">>> 清理完成"

distclean: clean
	@echo ">>> 清理源码目录 ..."
	rm -rf $(SRCDIR)/$(OPENSSL_SRCDIR)
	rm -rf $(SRCDIR)/$(LIBOSIP2_SRCDIR)
	rm -rf $(SRCDIR)/$(LIBMNL_SRCDIR)
	rm -rf $(SRCDIR)/$(LIBEXOSIP2_SRCDIR)
	rm -rf $(SRCDIR)/$(MXML_SRCDIR)
	@echo ">>> 清理完成"