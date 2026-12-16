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
> It will be convenient to show structure of files for solving this task
>~/sa.it-academy.by/
>  ├── .github/
>  │   └── workflows/
>  │       └── mysql_manage.yml              # GitHub Action workflow
>  └── Anatoliy_Radevich/
>      └── 08.Ansible.Workshop/              # My folder for Homework08
>          ├── ansible.cfg
>          ├── inventory.ini
>          ├── manage_mysql.yml              # Ansible-playbook
>          └── README.md                     # File with description of solutions task1 and task2

> I need to hide password in **GitHub Repository secrets** further in workflow-file *mysql_manage.yml*
------------------------------------------------------------------------------------------------------------------------------------------
> 1. https://github.com/AnatoliyRadevich1/sa.it-academy.by
> 2. Tab "Settings" (in menu in the top of page).
> 3. Menu from left side of the page -> Menu section "Security and quality" -> Secrets and variables -> Actions
> 4. Press green button "New repository secret"
> 5. Fill in two fields (obligatory):
>    - Name: MYSQL_USER_PASSWORD
>    - Secret: <MY-HIDDEN-SECRET>>
>
> Name:
> *MYSQL_USER_PASSWORD* (You can find it in workflow-file *mysql_manage.yml* in string: DB_PASSWORD: ${{ secrets.MYSQL_USER_PASSWORD }})
> Secret:
> 6. Press green button "Add secret"
> 7. Next time I can visit https://github.com/AnatoliyRadevich1/sa.it-academy.by/settings/secrets/actions to manage my passwords (secrets)
-------------------------------------------------------------------------------------------------------------------------------------------

> Activate Ansible-surrounding (from Homework07)
```bash
source ../07.Ansible.Start/.venv/bin/activate
```

> Create config-file inventory.ini for connection to 192.168.201.1
> not *ws-1 ansible_host=192.168.201.1 ansible_user=root ansible_ssh_common_args='-o ProxyJump=jump_sa@178.124.206.53:32511'*
> because according Homework "The runner must be **self-hosted and located in the lab network**" 
```bash
cat << 'EOF' > inventory.ini
[targets]
ws-1 ansible_host=192.168.201.1 ansible_user=root
EOF
```

> Create playbook-file manage_mysql.yml
```bash
cd ~/sa.it-academy.by/Anatoliy_Radevich/08.Ansible.Workshop

cat << 'EOF' > manage_mysql.yml
---
- name: Manage MySQL database and user
  hosts: targets
  become: true

  vars:
    db_name: "app_db"
    db_user: "app_user"
    db_password: ""
    db_state: "present" # accepts 'present' or 'absent'

  tasks:
    - name: Ensure Python PyMySQL library is installed on target host
      ansible.builtin.apt:
        name: python3-pymysql
        state: present
        update_cache: true
      when: db_state == "present"

    - name: Manage MySQL database ({{ db_state }})
      ansible.mysql.mysql_db:
        name: "{{ db_name }}"
        state: "{{ db_state }}"
        login_unix_socket: /var/run/mysqld/mysqld.sock

    - name: Manage MySQL user ({{ db_state }})
      ansible.mysql.mysql_user:
        name: "{{ db_user }}"
        password: "{{ db_password }}"
        priv: "{{ db_name }}.*:ALL"
        host: "%"
        state: "{{ db_state }}"
        login_unix_socket: /var/run/mysqld/mysqld.sock
      no_log: true
EOF
```

> I created secret in **Github repo -> Settings -> Secrets and variables -> Actions -> New repository secret -> Add secret**
> No I can free create workflow-file *mysql_manage.yml* in *~/sa.it-academy.by/.github/workflows/mysql_manage.yml*

> Create workflow-file mysql_manage.yml
```bash
cd ~/sa.it-academy.by/.github/workflows/

cat << 'EOF' > mysql_manage.yml
name: Manage MySQL DB and User

on:
  workflow_dispatch:
    inputs:
      db_name:
        description: 'Database name'
        required: true
        type: string
        default: 'workshop_db'
      db_user:
        description: 'MySQL username'
        required: true
        type: string
        default: 'workshop_user'
      action:
        description: 'Action to perform'
        required: true
        type: choice
        default: 'create'
        options:
          - create
          - delete

jobs:
  configure-mysql:
    runs-on: [self-hosted, Linux, X64]
    defaults:
      run:
        working-directory: Anatoliy_Radevich/08.Ansible.Workshop

    steps:
      - name: Checkout repository
        uses: actions/checkout@v4

      - name: Install ansible.mysql collection
        run: ansible-galaxy collection install ansible.mysql

      - name: Map action input to Ansible state
        id: set_state
        run: |
          if [ "${{ inputs.action }}" == "create" ]; then
            echo "state=present" >> "$GITHUB_OUTPUT"
          else
            echo "state=absent" >> "$GITHUB_OUTPUT"
          fi

      - name: Run Ansible playbook
        env:
          DB_PASSWORD: ${{ secrets.MYSQL_USER_PASSWORD }}
        run: |
          ansible-playbook -i inventory.ini manage_mysql.yml \
            --extra-vars "db_name=${{ inputs.db_name }} db_user=${{ inputs.db_user }} db_state=${{ steps.set_state.outputs.state }} db_password=$DB_PASSWORD"
EOF
```

> Deactivate Ansible-surrounding
```bash
deactivate
```

>Push
```bash
cd /home/user/sa.it-academy.by/
git checkout md-sa2-37-26
git add Anatoliy_Radevich/08.Ansible.Workshop .github/workflows/mysql_manage.yml
git commit -m "Added Homework 08"
git push origin md-sa2-37-26
```

> Run workflow
> https://github.com/AnatoliyRadevich1/sa.it-academy.by/actions
> In top menu tab "Actions"
> Press green button "I understand my workflows, go ahead and enable them"
> In menu from left side "Manage MySQL DB and User"
> Run workflow 

> I see 1 workflow with YELLOW round in https://github.com/AnatoliyRadevich1/sa.it-academy.by/actions/workflows/mysql_manage.yml
> https://github.com/AnatoliyRadevich1/sa.it-academy.by/settings/actions/runners
> Press green button "New self-hosted runner" -> Linux -> X64 Architecture
> I see auto-created code on page (block **Download** and block **Configure**)
> Enter in VM it-academy *ws-1* and install Ansible
```bash
ssh -J jump_sa@178.124.206.53:32511 root@192.168.201.1

apt update && apt install -y ansible curl tar
useradd -m -s /bin/bash runner
echo "runner ALL=(ALL) NOPASSWD:ALL" > /etc/sudoers.d/runner
su - runner
```

> Use autogenerated code from block **Download**
```bash
# Create a folder
mkdir actions-runner && cd actions-runner
# Download the latest runner package
curl -o actions-runner-linux-x64-2.338.2.tar.gz -L https://github.com/actions/runner/releases/download/v2.338.2/actions-runner-linux-x64-2.338.2.tar.gz
# Optional: Validate the hash
echo "<MY-HIDDEN-HASH-CODE>  actions-runner-linux-x64-2.338.2.tar.gz" | shasum -a 256 -c
# Extract the installer
tar xzf ./actions-runner-linux-x64-2.338.2.tar.gz
```

> Use autogenerated code from block **Configure**
```bash
# Create the runner and start the configuration experience
./config.sh --url https://github.com/AnatoliyRadevich1/sa.it-academy.by --token <MY-SECRET-TOKEN>>
# Enter the name of the runner group to add this runner to: [press Enter for Default] <- **I press button Enter**
# Enter the name of runner: [press Enter for ws-1] <- **I press button Enter**
# This runner will have the following labels: 'self-hosted', 'Linux', 'X64' 
# Enter any additional labels (ex. label-1,label-2): [press Enter to skip] <- **I press button Enter**
# Enter name of work folder: [press Enter for _work] <- **I press button Enter**
# Last step, run it!
./run.sh
# Connected to GitHub
# Current runner version: '2.338.2'
# 2026-12-16 22:32:42Z: Listening for Jobs
# 2026-12-16 22:32:44Z: Running job: configure-mysql
# 2026-12-16 22:33:00Z: Job configure-mysql completed with result: Failed
```

>Work with mistakes **in my VM** (I opened second console)
```bash
cat << 'EOF' > inventory.ini
[targets]
ws-1 ansible_connection=local
#ws-1 ansible_host=192.168.201.1 ansible_user=root
EOF


cd ~/sa.it-academy.by
git add Anatoliy_Radevich/08.Ansible.Workshop/inventory.ini
git commit -m "Use local connection in inventory.ini for self-hosted runner"
git push origin md-sa2-37-26
```
> https://github.com/AnatoliyRadevich1/sa.it-academy.by/actions/workflows/mysql_manage.yml
> Press green button "Run workflow" (action to perform - Create)
> In console in VM *ws-1* I see
> *Connected to GitHub*
> *Current runner version: '2.338.2'*
> *2026-12-16 22:38:01Z: Listening for Jobs*
> *2026-12-16 22:40:37Z: Running job: configure-mysql*
> *2026-12-16 22:40:51Z: Job configure-mysql completed with result: Succeeded*

> Press green button "Run workflow" (action to perform - Delete)
> In console in VM *ws-1* I see new strings
> *2026-12-16 22:44:49Z: Running job: configure-mysql*
> *2026-12-16 22:44:59Z: Job configure-mysql completed with result: Succeeded*

> I see 2 workflow with GREEN round in https://github.com/AnatoliyRadevich1/sa.it-academy.by/actions/workflows/mysql_manage.yml

> Check DB in VM ws-1
```bash
ssh -J jump_sa@178.124.206.53:32511 root@192.168.201.1
mysql -e "SHOW DATABASES;"
# +--------------------+
# | Database           |
# +--------------------+
# | information_schema |
# | mysql              |
# | performance_schema |
# | plu                |
# | sys                |
# | test               |
# +--------------------+
mysql -e "SELECT user, host FROM mysql.user;"
# +------------------+-----------+
# | user             | host      |
# +------------------+-----------+
# | plu              | %         |
# | test             | %         |
# | debian-sys-maint | localhost |
# | mysql.infoschema | localhost |
# | mysql.session    | localhost |
# | mysql.sys        | localhost |
# | root             | localhost |
# +------------------+-----------+
exit
```
