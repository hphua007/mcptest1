#!/bin/bash
# ============================================================================
# 上传压缩文件到 GitHub mcptest1 仓库
# 执行环境: Ubuntu 18.04 Linux 编译主机
# 工作目录: /home/ckzn/hphua/s626_sdk/tcpdump/
# ============================================================================
set -e

# === 配置区 ===
GITHUB_USER="hphua007"
GITHUB_REPO="mcptest1"
GITHUB_BRANCH="main"
GITHUB_REMOTE="https://github.com/${GITHUB_USER}/${GITHUB_REPO}.git"

# 当前目录 (所有压缩文件所在的目录)
SRC_DIR="/home/ckzn/hphua/s626_sdk/tcpdump"

# 本地仓库目录
REPO_DIR="${SRC_DIR}/${GITHUB_REPO}"

# Git 用户配置
GIT_USER_NAME="${GIT_USER_NAME:-hphua007}"
GIT_USER_EMAIL="${GIT_USER_EMAIL:-715433351@qq.com}"

# === 待上传的压缩文件列表 ===
COMPRESSED_FILES=(
    "libmnl-1.0.5.tar.bz2"
    "libexosip2-5.3.0.tar.gz"
    "libosip2-5.3.0.tar.gz"
    "libpcap-1.10.4.tar.gz"
    "tcpdump-4.99.5.tar.gz"
    "mxml-3.1.tar.gz"
    "openssl-1.1.1q.tar.gz"
)

echo "============================================"
echo " 上传压缩文件到 GitHub mcptest1"
echo "============================================"
echo ""

# === 步骤1: 检查 git 是否安装 ===
if ! command -v git &> /dev/null; then
    echo "[ERROR] git 未安装，请先安装 git:"
    echo "  sudo apt-get install -y git"
    exit 1
fi
echo "[OK] git 已安装: $(git --version)"

# === 步骤2: 设置 git 用户信息 ===
git config --global user.name "${GIT_USER_NAME}" 2>/dev/null
git config --global user.email "${GIT_USER_EMAIL}" 2>/dev/null
echo "[OK] Git 用户: ${GIT_USER_NAME} <${GIT_USER_EMAIL}>"

# === 步骤3: 检查源文件是否存在 ===
echo ""
echo ">> 检查压缩文件..."
MISSING_FILES=()
for f in "${COMPRESSED_FILES[@]}"; do
    if [ -f "${SRC_DIR}/${f}" ]; then
        SIZE=$(du -h "${SRC_DIR}/${f}" | cut -f1)
        echo "  [OK] ${f} (${SIZE})"
    else
        echo "  [MISSING] ${f}"
        MISSING_FILES+=("${f}")
    fi
done

if [ ${#MISSING_FILES[@]} -gt 0 ]; then
    echo ""
    echo "[WARN] 以下文件未找到，将被跳过:"
    for f in "${MISSING_FILES[@]}"; do
        echo "  - ${f}"
    done
fi

# === 步骤4: 克隆或更新仓库 ===
echo ""
if [ -d "${REPO_DIR}/.git" ]; then
    echo ">> 远程仓库已存在，拉取最新内容..."
    cd "${REPO_DIR}"
    git fetch origin "${GITHUB_BRANCH}"
    git reset --hard "origin/${GITHUB_BRANCH}"
else
    echo ">> 克隆远程仓库到 ${REPO_DIR} ..."
    mkdir -p "${REPO_DIR}"
    git clone "${GITHUB_REMOTE}" "${REPO_DIR}"
    cd "${REPO_DIR}"
fi
echo "[OK] 当前目录: $(pwd)"

# === 步骤5: 复制压缩文件到仓库 ===
echo ""
echo ">> 复制压缩文件到仓库..."
COPY_COUNT=0
for f in "${COMPRESSED_FILES[@]}"; do
    if [ -f "${SRC_DIR}/${f}" ]; then
        cp "${SRC_DIR}/${f}" "${REPO_DIR}/${f}"
        echo "  [OK] ${f} 已复制"
        ((COPY_COUNT++))
    fi
done
echo "[OK] 共复制 ${COPY_COUNT} 个文件"

# === 步骤6: 查看状态 ===
echo ""
echo ">> 当前仓库状态:"
git status

# === 步骤7: 添加并提交 ===
echo ""
echo ">> 添加文件并创建提交..."
git add "${COMPRESSED_FILES[@]}" 2>/dev/null || git add -A

# 检查是否有变更
if git diff --cached --quiet 2>/dev/null; then
    echo "[INFO] 没有新的变更，跳过提交"
else
    COMMIT_MSG="vendor: 添加第三方库源码包

添加交叉编译所需的全部第三方库源码包（共${COPY_COUNT}个）：
- libmnl-1.0.5.tar.bz2 (307 KB) - Minimal Netlink 库
- libexosip2-5.3.0.tar.gz (631 KB) - eXosip2 SIP 高级封装
- libosip2-5.3.0.tar.gz (705 KB) - GNU oSIP SIP 协议栈
- libpcap-1.10.4.tar.gz (930 KB) - 网络抓包库
- tcpdump-4.99.5.tar.gz (1.9 MB) - 网络抓包工具
- mxml-3.1.tar.gz (8.8 MB) - Mini-XML 轻量级XML解析库
- openssl-1.1.1q.tar.gz (9.4 MB) - OpenSSL 加密库

目标架构: ARM Cortex-A 64-bit (aarch64-mix410-linux-gcc)"

    git commit -m "${COMMIT_MSG}"
    echo "[OK] 提交完成"
fi

# === 步骤8: 推送到远程 ===
echo ""
echo ">> 推送到 GitHub ..."
echo "    远程: ${GITHUB_REMOTE}"
echo "    分支: ${GITHUB_BRANCH}"
echo ""
echo "  [提示] 如需认证，请设置:"
echo "    export GITHUB_TOKEN=ghp_xxxxxx"
echo "    git remote set-url origin https://TOKEN@github.com/hphua007/mcptest1.git"
echo ""

git push origin "${GITHUB_BRANCH}"

echo ""
echo "============================================"
echo "  上传完成!"
echo "  仓库地址: https://github.com/hphua007/mcptest1"
echo "============================================"