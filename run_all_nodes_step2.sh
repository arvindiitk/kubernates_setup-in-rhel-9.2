# as root (or sudo -i)
# Initialize control plane (pick the pod network CIDR below for Calico)
kubeadm init --pod-network-cidr=192.168.0.0/16 --apiserver-advertise-address=192.168.181.216

