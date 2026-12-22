#!/usr/bin/env bash
set -euo pipefail
umask 077

project_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
web_ip="$(terraform -chdir="${project_root}/terraform" output -raw web_public_ip)"
db_ip="$(terraform -chdir="${project_root}/terraform" output -raw database_private_ip)"
db_password="$(terraform -chdir="${project_root}/terraform" output -raw database_password)"
db_name="$(terraform -chdir="${project_root}/terraform" output -raw database_name)"
db_username="$(terraform -chdir="${project_root}/terraform" output -raw database_username)"
app_repository="$(terraform -chdir="${project_root}/terraform" output -raw application_repository)"
key_file="${TRAVEL_MEMORY_SSH_KEY:-$HOME/.ssh/travel-memory.pem}"

mkdir -p "${project_root}/ansible/inventory"
cat > "${project_root}/ansible/inventory/hosts.ini" <<EOF
[web]
web-server ansible_host=${web_ip}

[database]
database-server ansible_host=${db_ip} ansible_ssh_common_args='-o ProxyCommand="ssh -i ${key_file} -o StrictHostKeyChecking=no -W %h:%p ubuntu@${web_ip}"'

[all:vars]
ansible_user=ubuntu
ansible_ssh_private_key_file=${key_file}
mongo_password=${db_password}
mongo_database=${db_name}
mongo_username=${db_username}
app_repository=${app_repository}
EOF

echo "Wrote ${project_root}/ansible/inventory/hosts.ini"

