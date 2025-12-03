# become root (or prefix each command with sudo)
sudo -i

# 1) Disable swap
swapoff -a
sed -i '/swap/d' /etc/fstab

# 2) Set SELinux permissive
setenforce 0
sed -i 's/^SELINUX=enforcing/SELINUX=permissive/' /etc/selinux/config

# 3) Load kernel modules & sysctl
cat > /etc/modules-load.d/k8s.conf <<'EOF'
overlay
br_netfilter
EOF
modprobe overlay
modprobe br_netfilter

cat > /etc/sysctl.d/k8s.conf <<'EOF'
net.bridge.bridge-nf-call-iptables = 1
net.bridge.bridge-nf-call-ip6tables = 1
net.ipv4.ip_forward = 1
EOF
sysctl --system

# 4) Install prerequisites
dnf install -y yum-utils device-mapper-persistent-data lvm2 curl

# 5) Add Docker repo (for containerd) and install containerd
yum-config-manager --add-repo https://download.docker.com/linux/rhel/docker-ce.repo
dnf install -y containerd.io

# 6) Configure containerd and use systemd cgroup
mkdir -p /etc/containerd
containerd config default > /etc/containerd/config.toml
sed -i 's/SystemdCgroup = false/SystemdCgroup = true/' /etc/containerd/config.toml

systemctl daemon-reload
systemctl enable --now containerd

# 7) Add Kubernetes repo and install kubeadm, kubelet, kubectl
cat > /etc/yum.repos.d/kubernetes.repo <<'EOF'
[kubernetes]
name=Kubernetes Repo
baseurl=https://pkgs.k8s.io/core:/stable:/v1.30/rpm/
enabled=1
gpgcheck=1
gpgkey=https://pkgs.k8s.io/core:/stable:/v1.30/rpm/repodata/repomd.xml.key
EOF

dnf install -y kubeadm kubelet kubectl
systemctl enable --now kubelet

# 8) (Lab option) Disable firewalld to avoid firewall issues, or open required ports if you must keep it enabled:
# Disable (recommended for quick lab):
systemctl disable --now firewalld

# If you prefer to keep firewall:
# firewall-cmd --permanent --add-port=6443/tcp
# firewall-cmd --permanent --add-port=2379-2380/tcp
# firewall-cmd --permanent --add-port=10250/tcp
# firewall-cmd --permanent --add-port=10251/tcp
# firewall-cmd --permanent --add-port=10252/tcp
# firewall-cmd --reload

