# Ciliverse Charts Repository

Ciliverse Helm Charts 仓库。站点：https://charts.cillian.website

当前 **cilikube** Chart：**1.8.0**（app `v1.8.0`，默认镜像 `ghcr.io/ciliverse/cilikube{,-web}:v1.8.0`）。

## 快速开始

```bash
helm repo add ciliverse https://charts.cillian.website
helm repo update
helm search repo ciliverse

# 仅首次安装生成密钥，后续升级沿用原文件。
umask 077
values="$HOME/.cilikube-values.yaml"
test -e "$values" || cat > "$values" <<EOF
secrets:
  jwtSecret: "$(openssl rand -hex 32)"
  encryptionKey: "$(openssl rand -hex 16)"
EOF

helm upgrade --install cilikube ciliverse/cilikube --version 1.8.0 \
  --namespace cilikube --create-namespace -f "$values" --wait
kubectl -n cilikube port-forward svc/cilikube-frontend 8888:80
```

打开 <http://127.0.0.1:8888>。首次安装后请立即修改管理员密码。升级前备份原数据库、上传文件、配置和密钥。默认使用单实例 SQLite。启用 PostgreSQL 多副本前请阅读 [部署与权限说明](https://github.com/ciliverse/cilikube/blob/v1.8.0/deployments/helm/README.md)。

以下监控组件按需单独安装。

```bash
helm install monitor-operator ciliverse/monitor-operator \
  --namespace monitoring --create-namespace
```

## 可用 Charts

| Chart | 最新版本 | 说明 |
|-------|----------|------|
| **cilikube** | 1.8.0 | 多集群控制台、OIDC、项目配额与恢复演练（源码来自 [cilikube](https://github.com/ciliverse/cilikube)） |
| **monitor-operator** | 0.1.0 | 监控栈 Operator |

## 与 cilikube 同步

Chart **源码真相源**：`cilikube/deployments/helm/cilikube`。本仓库只做发布镜像。

```bash
# 同机已有 cilikube 克隆时：
./sync-cilikube-chart.sh

# 或指定路径：
./sync-cilikube-chart.sh /path/to/cilikube
```

流程：

1. 在 cilikube 仓库改 Chart / 升版本号  
2. 运行 `./sync-cilikube-chart.sh`（rsync → `helm package` → 更新 `index.yaml`）  
3. 更新 `ciliverse/charts/index.html` 的 banner / 资产列表（如有需要）  
4. 提交本仓库，并将 `ciliverse/charts/` 发布到 `charts.cillian.website`

## 目录结构

```
.
├── ciliverse/
│   ├── charts/                 # 对外托管：*.tgz + index.yaml + index.html
│   ├── cilikube/               # cilikube chart 镜像源码
│   └── monitor-operator/       # monitor-operator chart 源码
├── sync-cilikube-chart.sh      # 从 cilikube 同步并打包
└── README.md
```

## 部署到站点

```bash
# 示例：rsync 到静态站点根目录
rsync -av --delete ciliverse/charts/ user@server:/var/www/charts/
```

或 push 本仓库后由现有 CI/主机拉取。

## 链接

- 站点：https://charts.cillian.website  
- 索引：https://charts.cillian.website/index.yaml  
- CiliKube：https://github.com/ciliverse/cilikube  
- Demo：https://cilikube.cillian.website  

## 许可证

MIT
