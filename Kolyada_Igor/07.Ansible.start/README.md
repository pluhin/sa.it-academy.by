# 07.Ansible.start — Ansible Homework

## Infrastructure (IT-ACADEMY DC)

| Role | Host | IP |
|------|------|-----|
| Control Node | Work sa-6 | 192.168.202.6 |
| Managed Node | target ws-3 | 192.168.201.3 |

- **SSH access:** ed25519 key copied via `ssh-copy-id`
- **Inventory:** `target1 ansible_host=192.168.201.3 ansible_user=root ansible_port=22`
- **Ansible version:** installed from the official PPA on Ubuntu

## Project Structure

```
07.Ansible.start/
├── README.md
├── ansible.cfg
├── inventory.ini
├── playbooks/
│   ├── hello.yml
│   ├── install_package.yml
│   └── manage_users.yml
└── group_vars/
    └── all.yml
```

## HW1 — Install Ansible and First Playbook

### Installation

```bash
sudo apt update
sudo apt install software-properties-common -y
sudo add-apt-repository --yes --update ppa:ansible/ansible
sudo apt install ansible -y
ansible --version
```

### Playbook `playbooks/hello.yml`

```yaml
---
- name: First play - Hello Ansible
  hosts: localhost
  gather_facts: false
  tasks:
    - name: Print Hello message
      ansible.builtin.debug:
        msg: "Hello, Ansible!"
```

### Run

```bash
ansible-playbook playbooks/hello.yml
```

### Result

```
TASK [Print Hello message] *****************************************************
ok: [localhost] => {
    "msg": "Hello, Ansible!"
}

PLAY RECAP *********************************************************************
localhost : ok=1 changed=0 unreachable=0 failed=0 skipped=0 rescued=0 ignored=0
```

## HW2 — Install a Package on a Remote Host

### Inventory `inventory.ini`

```ini
[webservers]
target1 ansible_host=192.168.201.3 ansible_user=root ansible_port=22

[all:vars]
ansible_python_interpreter=/usr/bin/python3
```

### Connection check

```bash
ansible all -m ping
```

Result: `target1 | SUCCESS => { "ping": "pong" }`

### Playbook `playbooks/install_package.yml`

```yaml
---
- name: Install a basic package on remote host
  hosts: webservers
  become: true
  tasks:
    - name: Install htop package
      ansible.builtin.apt:
        name: htop
        state: present
        update_cache: yes
```

### Run

```bash
ansible-playbook playbooks/install_package.yml
```

### Result

```
PLAY RECAP *********************************************************************
target1 : ok=2 changed=1 unreachable=0 failed=0 skipped=0 rescued=0 ignored=0
```

### Verification

```bash
ansible webservers -m command -a "htop --version"
```

Output: `htop 3.0.5`

## HW3 — Manage Users and Groups

### Parameterization `group_vars/all.yml`

```yaml
---
new_user_name: "devops_user"
new_group_name: "devops_group"
new_user_password_hash: "$6$rounds=656000$..."
new_user_shell: "/bin/bash"
```

Password hash generated with:

```bash
openssl passwd -6 "YourSecurePassword123"
```

### Playbook `playbooks/manage_users.yml`

```yaml
---
- name: Manage users and groups on remote host
  hosts: webservers
  become: true
  tasks:
    - name: Ensure group exists
      ansible.builtin.group:
        name: "{{ new_group_name }}"
        state: present

    - name: Create user and assign to group
      ansible.builtin.user:
        name: "{{ new_user_name }}"
        group: "{{ new_group_name }}"
        groups: "{{ new_group_name }}"
        password: "{{ new_user_password_hash }}"
        shell: "{{ new_user_shell }}"
        create_home: yes
        state: present
        update_password: on_create
```

### Run

```bash
ansible-playbook playbooks/manage_users.yml
```

### Verification on target node

```bash
ansible webservers -m command -a "getent group devops_group"
ansible webservers -m command -a "id devops_user"
ansible webservers -m command -a "ls -la /home/devops_user"
ansible webservers -m command -a "passwd -S devops_user"
```

Expected:
- group `devops_group` exists;
- user `devops_user` has uid/gid and belongs to `devops_group`;
- home directory `/home/devops_user` is created;
- `passwd -S` shows `P` (password set).

### Parameterization check

```bash
ansible-playbook playbooks/manage_users.yml \
  -e "new_user_name=testuser new_group_name=testgroup"

ansible webservers -m command -a "id testuser"
ansible webservers -m command -a "getent group testgroup"
```

This proves the playbook is not hardcoded and accepts dynamic user/group names.

## Summary

| Task | Playbook | Target | Status |
|------|----------|--------|--------|
| HW1 | `hello.yml` | localhost (sa-6) | ok=1 failed=0 |
| HW2 | `install_package.yml` | 192.168.201.3 | htop 3.0.5 installed |
| HW3 | `manage_users.yml` | 192.168.201.3 | devops_user / devops_group created |
