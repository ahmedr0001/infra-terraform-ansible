[app]
%{ for index, ip in app_private_ips ~}
app_${index + 1} ansible_host=${ip}
%{ endfor ~}


# Forces the jump through bastion, explicitly using the SSH key and ignoring fingerprints
[app:vars]
ansible_ssh_common_args='-o ProxyJump=ubuntu@${bastion_public_ip} -o StrictHostKeyChecking=no'