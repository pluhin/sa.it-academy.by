# Homework 02. GIT. Local

## Assignment 1: Initializing a Local Repository
```bash
mkdir ~/git-sandbox
cd ~/git-sandbox
git init
echo "# My DevOps Project" > README.md
git add README.md
git commit -m "Initial commit with README"

# Basic Version Control
git branch feature-branch
git checkout feature-branch
echo "This project is for learning Git." >> README.md
git commit -am "Add project description"
git checkout master
git merge feature-branch

# Exploring Git History
git log
git log --oneline --graph --decorate
git show HEAD

# Creating and Applying Tags
git tag v1.0
git tag
echo "Update for v2.0" >> README.md
git commit -am "Update README for v2.0"
git tag -a v2.0 -m "Release version 2.0"

# Undoing Changes
git checkout -b bug-fix
echo "Bug fix 1" >> README.md
git commit -am "Fix bug 1"
echo "Bug fix 2" >> README.md
git commit -am "Fix bug 2"
git reset --soft HEAD~1

# Stashing Changes
git checkout -b experimental-feature
echo "Experimental changes" >> README.md
git stash
git checkout master
echo "Changes in master" >> README.md
git commit -am "Add changes in main branch"
git stash apply
# Resolving conflict:
nano README.md # (removed conflict markers)
git add README.md
git commit -m "Resolve merge conflict after stash apply"

# Git Aliases and Configuration
git config --global user.name "Igor"
git config --global user.email "rodzerharit@gmail.com"
git config --global alias.st status
git config --list
git st
