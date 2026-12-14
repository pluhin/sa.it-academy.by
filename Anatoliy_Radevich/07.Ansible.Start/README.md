## Common info
> All tasks I will do in VM in folder */home/user/sa.it-academy.by/Anatoliy_Radevich/07.Ansible.Start*


## Task1
> Ubuntu 24.04 installed on VM
> Check architecture before installation (commands *arch* or *uname -m*). Result - aarch64
```bash
arch
```
> Update packages & install module *Venv* for Python-3
```bash
sudo apt update
sudo apt install -y python3-venv
```
> Create and activate virtual surrounding *.venv*
```bash
python3 -m venv .venv
source .venv/bin/activate
```
> Now I work in venv-surrounding
>*(.venv) user@user:~/sa.it-academy.by/Anatoliy_Radevich/07.Ansible.Start*

>Install Ansible (very slow downloading of 53 Mb), check installed version
```bash
pip install ansible
ansible --version
```
> Download failed. Try another way
> Install Ansible-core (light version of Ansible)
```bash
pip install ansible-core
ansible --version
```
>Once again failed. Once again try
```bash
pip install --default-timeout=1000 ansible-core
```

> Create config-file *ansible.cfg*. This is main config file of Ansible with how-to-work instruction
```bash
cat << 'EOF' > ansible.cfg
[defaults]
inventory = ./inventory.ini
host_key_checking = False
EOF
```
> Create config-file *inventory.ini*. This is file with list of hosts.
> These hosts are ruled by Ansible
```bash
cat << 'EOF' > inventory.ini
[local]
localhost ansible_connection=local
EOF
```
> Create playbook *hello.yml*
```bash
cat << 'EOF' > hello.yml
---
- name: First Ansible Playbook
  hosts: local
  gather_facts: false

  tasks:
    - name: Print greeting message
      ansible.builtin.debug:
        msg: "Hello, Ansible!"
EOF
```
>Run playbook
```bash
ansible-playbook hello.yml
```
>Result

>PLAY [First Ansible Playbook] ***
>TASK [Print greeting message] ***
>ok: [localhost] => {
>    "msg": "Hello, Ansible!"
>}
>PLAY RECAP ***
>localhost: ok=1    changed=0    unreachable=0    failed=0    skipped=0    rescued=0    ignored=0 

> (optionally)Exit from venv-surrounding
```bash
deactivate
```
> (optionally)Enter in venv-surrounding
```bash
source .venv/bin/activate
```


## Task2
> As I understood, I need to use VM *ws-1* (192.168.201.1)
> I have yet ssh-key to bastion-proxy-server. That's why I can enter in *ws-1*
> Try to enter im *ws-1*
```bash
ssh -J jump_sa@178.124.206.53:32511 root@192.168.201.1
#succeed
exit
```
> Enter in venv-surrounding
```bash
source .venv/bin/activate
```
>Type access to *ws-1* in file *inventory.ini*
```bash
cat << 'EOF' > inventory.ini
[local]
localhost ansible_connection=local

[targets]
ws-1 ansible_host=192.168.201.1 ansible_user=root ansible_ssh_common_args='-o ProxyJump=jump_sa@178.124.206.53:32511'
EOF
```
> Ping *ws-1*
```bash
ansible targets -m ping
```
> Result
> ws-1 | SUCCESS => {
>     "ansible_facts": {
>         "discovered_interpreter_python": "/usr/bin/python3.10"
>     },
>     "changed": false,
>     "ping": "pong"
> }

> Create file (playbook-file) *install_htop.ini* for installing *htop-package* on *ws-1*
```bash
cat << 'EOF' > install_htop.yml
---
- name: Install basic package on remote host
  hosts: targets
  become: true

  tasks:
    - name: Update apt cache and install htop
      ansible.builtin.apt:
        name: htop
        state: present
        update_cache: true
EOF
```

> Run playbook-file *install_htop.ini*
```bash
ansible-playbook install_htop.yml
```

> Result
> ws-1: ok=2 changed=1 unreachable=0 failed=0 skipped=0 rescued=0 ignored=0

> Check installation *htop* on *ws-1*
```bash
ansible targets -m command -a "htop --version"
```
> Result
> htop 3.0.5

> (optionally)Exit from venv-surrounding
```bash
deactivate
```


## Task3
> Enter in venv-surrounding
```bash
source .venv/bin/activate
```

> Type file-playbook *manage_users.yml* with block of code *vars* (for changeable values)
```bash
cat << 'EOF' > manage_users.yml
---
- name: Manage users and groups on remote host
  hosts: targets
  become: true

  vars:
    target_group: "devops_team"
    target_user: "anatoliy"
    target_password: "MySecretPassword123!"

  tasks:
    - name: Ensure target group exists
      ansible.builtin.group:
        name: "{{ target_group }}"
        state: present

    - name: Create user, assign to group, and set password
      ansible.builtin.user:
        name: "{{ target_user }}"
        group: "{{ target_group }}"
        password: "{{ target_password | password_hash('sha512') }}"
        shell: /bin/bash
        create_home: true
        state: present
EOF
```

 Run file-playbook *manage_users.yml*
```bash
ansible-playbook manage_users.yml
```
> Result
> ws-1: ok=3 changed=2 unreachable=0 failed=0 skipped=0 rescued=0 ignored=0 


> Check results
```bash
ansible targets -m command -a "id anatoliy"
# Result
# ws-1 | CHANGED | rc=0 >>
# uid=1000(anatoliy) gid=1000(devops_team) groups=1000(devops_team)

ansible targets -b -m command -a "grep anatoliy /etc/shadow"
# Result
# ws-1 | CHANGED | rc=0 >>
# anatoliy:$6$rounds=ENCRYPTED-SHA512-KEY/...
```

> Show running file-playbook *manage_users.yml* with new changeble values
```bash
ansible-playbook manage_users.yml -e "target_user=student_test target_group=it_academy target_password=NewPass456"
```
> Result
> ws-1: ok=3 changed=2 unreachable=0 failed=0 skipped=0 rescued=0 ignored=0 

> Check results in *ws-1* with new values in block *vars* of file-playbook *manage_users.yml*
---------------------------------------------------------
| Name of value   | old value            | new value    |
|-----------------|----------------------|--------------|
| target_group    | devops_team          | it_academy   | 
| target_user     | anatoliy             | student_test |
| target_password | MySecretPassword123! | NewPass456   |
---------------------------------------------------------

> Check old id in *ws-1*
```bash
ansible targets -m command -a "id anatoliy"
# Result
# ws-1 | CHANGED | rc=0 >>
# uid=1000(anatoliy) gid=1000(devops_team) groups=1000(devops_team)
```

> Check old password in *ws-1* in /etc/shadow
```bash
ansible targets -b -m command -a "grep anatoliy /etc/shadow"
# Result
# ws-1 | CHANGED | rc=0 >>
# anatoliy:$6$rounds=ENCRYPTED-SHA512-KEY/...
```


> Check new id in *ws-1*
```bash
ansible targets -m command -a "id student_test"
# Result
# ws-1 | CHANGED | rc=0 >>
# uid=1001(student_test) gid=1001(it_academy) groups=1001(it_academy)
```

> Check new password in *ws-1* in /etc/shadow 
```bash
ansible targets -b -m command -a "grep student_test /etc/shadow"
# Result
# ws-1 | CHANGED | rc=0 >>
# student_test:$6$rounds=ENCRYPTED-SHA512-KEY/...
```
> Check wrong data 
```bash
ansible targets -m command -a "id not_existed_test"
# Result is planned error message
# ws-1 | FAILED | rc=1 >>
# id: ‘not_existed_test’: no such userThe command exited with a non-zero return code.

ansible targets -b -m command -a "grep not_existed_test /etc/shadow"
# Result is planned error message
# ws-1 | FAILED | rc=1 >>
# The command exited with a non-zero return code.
```

> (optionally)Exit from venv-surrounding
```bash
deactivate
```
