# 08. Ansible Workshop

Configuration management with Ansible and database automation via GitHub Actions.

## Repository Structure

```
text
.
├── .github/
│   └── workflows/
│       └── mysql-manage.yml
└── 08.Ansible.Workshop/
    ├── README.md
    ├── inventory.ini
    ├── nginx-playbook.yml
    ├── mysql-playbook.yml
    ├── templates/
    │   ├── index.html.j2
    │   └── vhost.conf.j2
    └── screenshots/
        ├── dispatch-create.png
        ├── job-create.png
        ├── dispatch-delete.png
        └── job-delete.png

Homework Assignment 1: Nginx with Two Virtual Hosts
Overview

The nginx-playbook.yml playbook installs and configures Nginx on the target host (192.168.201.3) and creates two virtual hosts using Jinja2 templates:

    site1.local → /var/www/site1

    site2.local → /var/www/site2

For each virtual host, an index.html page is generated from templates/index.html.j2 with unique data (virtual host name, virtual host FQDN, server hostname, and server FQDN). The default Nginx site is removed, and the service is restarted via a handler when configuration changes.
Inventory (inventory.ini)
ini

[webservers]
web1 ansible_host=192.168.201.3 ansible_user=root

[dbservers]
db1 ansible_host=192.168.201.3 ansible_user=root

Templates

templates/vhost.conf.j2
nginx

server {
    listen 80;
    server_name {{ item.fqdn }};

    root /var/www/{{ item.name }};
    index index.html;

    location / {
        try_files $uri $uri/ =404;
    }
}

templates/index.html.j2
html

<!DOCTYPE html>
<html>
<head>
    <title>{{ item.name }} ({{ item.fqdn }})</title>
</head>
<body>
    <h1>Virtual Host: {{ item.name }}</h1>
    <p><strong>VHost FQDN:</strong> {{ item.fqdn }}</p>
    <p><strong>Server Hostname:</strong> {{ ansible_hostname }}</p>
    <p><strong>Server FQDN:</strong> {{ ansible_fqdn }}</p>
</body>
</html>

Run and Verify

From the Ansible control node:
bash

cd 08.Ansible.Workshop
ansible-playbook -i inventory.ini nginx-playbook.yml

Verify that both virtual hosts return different HTML pages:
bash

curl -H "Host: site1.local" http://192.168.201.3
curl -H "Host: site2.local" http://192.168.201.3

Expected result:

    site1.local serves the page for site1.

    site2.local serves the page for site2.

    Both pages contain the server hostname and FQDN.

Playbook execution recap:
text

web1 : ok=8 changed=7 unreachable=0 failed=0 skipped=0 rescued=0 ignored=0

Homework Assignment 2: Manage a MySQL Database from GitHub Actions
Overview

The mysql-playbook.yml playbook manages a MySQL database and its user using the ansible.mysql collection (ansible.mysql.mysql_db and ansible.mysql.mysql_user). It supports both creation and deletion through variables, so a single playbook covers both operations:
Variable	Description	Default
db_name	MySQL database name	testdb
db_user	MySQL user name	testuser
desired_state	present (create) or absent (delete)	present
db_password	Password for the MySQL user	(from secret)

Sensitive tasks are marked with no_log: true to prevent the password from leaking into the job log.
Playbook (mysql-playbook.yml)
yaml

---
- name: Manage MySQL database and user
  hosts: dbservers
  become: true
  vars:
    db_name: "{{ db_name | default('testdb') }}"
    db_user: "{{ db_user | default('testuser') }}"
    desired_state: "{{ desired_state | default('present') }}"
    db_password: "{{ db_password }}"

  tasks:
    - name: Ensure database is {{ desired_state }}
      ansible.mysql.mysql_db:
        name: "{{ db_name }}"
        state: "{{ desired_state }}"
        login_unix_socket: /var/run/mysqld/mysqld.sock
      no_log: true

    - name: Ensure user is {{ desired_state }}
      ansible.mysql.mysql_user:
        name: "{{ db_user }}"
        host: "%"
        password: "{{ db_password }}"
        priv: "{{ db_name }}.*:ALL"
        state: "{{ desired_state }}"
        login_unix_socket: /var/run/mysqld/mysqld.sock
      no_log: true

Prerequisites

    Install the ansible.mysql collection on the control node:
    bash

    ansible-galaxy collection install ansible.mysql

    Ensure python3-pymysql is installed on the target host:
    bash

    ansible -i 08.Ansible.Workshop/inventory.ini web1 -m apt -a "name=python3-pymysql state=present" --become

    Add the MySQL password as a GitHub repository secret:

        Repository → Settings → Secrets and variables → Actions → New repository secret

        Name: DB_PASSWORD

        Value: <your_mysql_user_password>

    Register a self-hosted runner inside the lab network on the control node:

        Repository → Settings → Actions → Runners → New self-hosted runner

        Labels: self-hosted, Linux, X64

        The runner must have access to ansible-playbook and SSH access to the target host 192.168.201.3.

GitHub Actions Workflow (.github/workflows/mysql-manage.yml)
yaml

name: Manage MySQL Database

on:
  workflow_dispatch:
    inputs:
      database_name:
        description: 'Database name'
        required: true
        type: string
      user_name:
        description: 'MySQL user name'
        required: true
        type: string
      action:
        description: 'Action: create or delete'
        required: true
        type: choice
        options:
          - create
          - delete

jobs:
  manage-mysql:
    runs-on: [self-hosted, Linux, X64]
    steps:
      - name: Checkout repository
        uses: actions/checkout@v4

      - name: Run Ansible playbook
        env:
          DB_PASSWORD: ${{ secrets.DB_PASSWORD }}
          ANSIBLE_HOST_KEY_CHECKING: "false"
        run: |
          STATE="present"
          if [ "${{ inputs.action }}" = "delete" ]; then STATE="absent"; fi

          ansible-playbook -i 08.Ansible.Workshop/inventory.ini \
            08.Ansible.Workshop/mysql-playbook.yml \
            --extra-vars "db_name=${{ inputs.database_name }}" \
            --extra-vars "db_user=${{ inputs.user_name }}" \
            --extra-vars "desired_state=$STATE" \
            --extra-vars "db_password=$DB_PASSWORD"

Running the Workflow

    Open the repository on GitHub and go to Actions → Manage MySQL Database.

    Click Run workflow.

    Select the required branch (md-sa2-37-26).

    Fill in the inputs:

        database_name: labdb

        user_name: labuser

        action: create

    Click Run workflow and wait for the job to finish.

Check the result on the MySQL host:
sql

SHOW DATABASES;
SELECT user, host FROM mysql.user;

The database labdb and the user labuser must be present.

    Run the workflow a second time with the same database_name and user_name, but with action: delete.

Check the host again:
sql

SHOW DATABASES;
SELECT user, host FROM mysql.user;

The database and user must be removed.
Screenshots:
Create Database and User
Dispatch form with inputs (action: create)
Finished job (create)
Delete Database and User
Dispatch form with inputs (action: delete)
Finished job (delete)
```
