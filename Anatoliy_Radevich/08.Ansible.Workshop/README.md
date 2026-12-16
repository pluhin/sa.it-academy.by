## Task1

> I have Ansible-surrounding in folder ~/sa.it-academy.by/Anatoliy_Radevich/07.Ansible.Start
```bash
cd ~/sa.it-academy.by/Anatoliy_Radevich/
mkdir 08.Ansible.Workshop
cd 08.Ansible.Workshop
```
> Activate Ansible-surrounding
```bash
source ../07.Ansible.Start/.venv/bin/activate
```

> Create config-file inventory.ini for connection to 192.168.201.1
```bash
cat << 'EOF' > inventory.ini
[targets]
ws-1 ansible_host=192.168.201.1 ansible_user=root ansible_ssh_common_args='-o ProxyJump=jump_sa@178.124.206.53:32511'
EOF
```

> Create config-file ansible.cfg to launch command *ansible-playbook nginx_vhosts.yml* further
```bash
cat << 'EOF' > ansible.cfg
[defaults]
inventory = ./inventory.ini
host_key_checking = False
EOF
```

>Create Jinja2-config-file in folder templates
```bash
cd ~/sa.it-academy.by/Anatoliy_Radevich/08.Ansible.Workshop
mkdir templates

cat << 'EOF' > templates/vhost.conf.j2
server {
    listen 80;
    server_name {{ item.domain }};

    root /var/www/{{ item.domain }};
    index index.html;

    location / {
        try_files $uri $uri/ =404;
    }
}
EOF
```
>Create index.html.j2  in folder templates
```bash
cat << 'EOF' > templates/index.html.j2
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>{{ item.site_title }}</title>
</head>
<body>
    <h1>Welcome to {{ item.domain }} ({{ item.site_title }})</h1>
    <ul>
        <li><strong>Host name:</strong> {{ ansible_hostname }}</li>
        <li><strong>FQDN:</strong> {{ ansible_fqdn }}</li>
    </ul>
</body>
</html>
EOF
```

> Create playbook-file

```bash
cd ~/sa.it-academy.by/Anatoliy_Radevich/08.Ansible.Workshop

cat << 'EOF' > nginx_vhosts.yml
---
- name: Install and configure Nginx with two virtual hosts
  hosts: targets
  become: true

  vars:
    vhosts:
      - domain: site1.local
        site_title: "First Virtual Host"
      - domain: site2.local
        site_title: "Second Virtual Host"

  tasks:
    - name: Update apt cache and install Nginx
      ansible.builtin.apt:
        name: nginx
        state: present
        update_cache: true

    - name: Remove default Nginx site symlink
      ansible.builtin.file:
        path: /etc/nginx/sites-enabled/default
        state: absent
      notify: Reload Nginx

    - name: Create document root directories for virtual hosts
      ansible.builtin.file:
        path: "/var/www/{{ item.domain }}"
        state: directory
        owner: www-data
        group: www-data
        mode: '0755'
      loop: "{{ vhosts }}"

    - name: Deploy index.html from template for each virtual host
      ansible.builtin.template:
        src: templates/index.html.j2
        dest: "/var/www/{{ item.domain }}/index.html"
        owner: www-data
        group: www-data
        mode: '0644'
      loop: "{{ vhosts }}"

    - name: Deploy Nginx virtual host config from template
      ansible.builtin.template:
        src: templates/vhost.conf.j2
        dest: "/etc/nginx/sites-available/{{ item.domain }}.conf"
        mode: '0644'
      loop: "{{ vhosts }}"
      notify: Reload Nginx

    - name: Enable virtual hosts by creating symlinks
      ansible.builtin.file:
        src: "/etc/nginx/sites-available/{{ item.domain }}.conf"
        dest: "/etc/nginx/sites-enabled/{{ item.domain }}.conf"
        state: link
      loop: "{{ vhosts }}"
      notify: Reload Nginx

  handlers:
    - name: Reload Nginx
      ansible.builtin.service:
        name: nginx
        state: reloaded
EOF
```
>Run playbook-file 
```bash
ansible-playbook nginx_vhosts.yml
```
> Result ws-1: ok=8 changed=7 unreachable=0 failed=0 skipped=0 rescued=0 ignored=0 

> Check status Nginx and response of each site
```bash
ansible targets -m command -a "systemctl is-active nginx"
#ws-1 | CHANGED | rc=0 >>
#active

ansible targets -m uri -a "url=http://127.0.0.1 headers='{\"Host\":\"site1.local\"}' return_content=yes"
#ws-1 | SUCCESS => {..."content":...<h1>Welcome to site1.local (First Virtual Host)</h1>...status: 200...}

ansible targets -m uri -a "url=http://127.0.0.1 headers='{\"Host\":\"site2.local\"}' return_content=yes"
#ws-1 | SUCCESS => {..."content":...<h1>Welcome to site2.local (Second Virtual Host)</h1>...status: 200...}
```

> (optionally) deactivate Ansible-surrounding
```bash
deactivate
```

## Task2
