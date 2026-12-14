# 07. Ansible start Homework
## Assignment 1: Setting Up Ansible
>5. Document the installation process and the steps you took to run the playbook.

1. Python version is Python 3.14.4
2. Install pipx
```
sudo apt update
sudo apt install pipx
pipx ensurepath
source ~/.bashrc
```
3. Install ansible

`pipx install --include-deps ansible`

4. Create playbook hello.yml and run it with:

`ansible-playbook hello.yml`

## Homework Assignment 2: Managing Remote Hosts
Playbook - *install-htop.yaml*  
Inventory - *inv.yaml*  
*group_vars/all_workers/vars.yaml* - jump host configuration  
Username to connect to managed host stored in vault - *group_vars/all_workers/vault.yml*

## Homework Assignment 3: Managing Users and Groups
Palybook - *user.yaml*  
User password and salt are stored in vault - *group_vars/all_workers/vault.yml*
