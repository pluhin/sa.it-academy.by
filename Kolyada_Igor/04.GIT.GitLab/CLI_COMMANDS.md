< igorkolyaday@MacBook-Air-Igor git-practice % git clone https://gitlab.com/DOBRY-MUZYKANT/gitlab-ci-homework/-/tree/3e69df3fb2b7f2cce5f13b96f476df59c3012f36/
Cloning into '3e69df3fb2b7f2cce5f13b96f476df59c3012f36'...
fatal: unable to access 'https://gitlab.com/DOBRY-MUZYKANT/gitlab-ci-homework/-/tree/3e69df3fb2b7f2cce5f13b96f476df59c3012f36/': The requested URL returned error: 403
igorkolyaday@MacBook-Air-Igor git-practice % git clone https://gitlab.com/DOBRY-MUZYKANT/gitlab-ci-homework.git
Cloning into 'gitlab-ci-homework'...
remote: HTTP Basic: Access denied. If a password was provided for Git authentication, the password was incorrect or you're required to use a token instead of a password. If a token was provided, it was either incorrect, expired, or improperly scoped. See https://gitlab.com/help/topics/git/troubleshooting_git.md#error-on-git-fetch-http-basic-access-denied
fatal: Authentication failed for 'https://gitlab.com/DOBRY-MUZYKANT/gitlab-ci-homework.git/'
igorkolyaday@MacBook-Air-Igor git-practice % ls
homework-github-actions
igorkolyaday@MacBook-Air-Igor git-practice % cd gitlab-ci-homework
cd: no such file or directory: gitlab-ci-homework
igorkolyaday@MacBook-Air-Igor git-practice % git clone https://gitlab.com/DOBRY-MUZYKANT/gitlab-ci-homework    
Cloning into 'gitlab-ci-homework'...
Username for 'https://gitlab.com': DOBRY-MUZYKANT
Password for 'https://DOBRY-MUZYKANT@gitlab.com': 
remote: You are not allowed to download code from this project.
fatal: unable to access 'https://gitlab.com/DOBRY-MUZYKANT/gitlab-ci-homework.git/': The requested URL returned error: 403
igorkolyaday@MacBook-Air-Igor git-practice % ls
homework-github-actions
igorkolyaday@MacBook-Air-Igor git-practice % cd gitlab-ci-homework                                         
cd: no such file or directory: gitlab-ci-homework
igorkolyaday@MacBook-Air-Igor git-practice % git credential-osxkeychain erase

fatal: failed to erase: -1
igorkolyaday@MacBook-Air-Igor git-practice % git clone https://gitlab.com/DOBRY-MUZYKANT/gitlab-ci-homework    
Cloning into 'gitlab-ci-homework'...
Username for 'https://gitlab.com': DOBRY-MUZYKANT
Password for 'https://DOBRY-MUZYKANT@gitlab.com': 
warning: redirecting to https://gitlab.com/DOBRY-MUZYKANT/gitlab-ci-homework.git/
remote: Enumerating objects: 3, done.
remote: Counting objects: 100% (3/3), done.
remote: Compressing objects: 100% (2/2), done.
remote: Total 3 (delta 0), reused 0 (delta 0), pack-reused 0 (from 0)
Receiving objects: 100% (3/3), done.
igorkolyaday@MacBook-Air-Igor git-practice % ls
gitlab-ci-homework	homework-github-actions
igorkolyaday@MacBook-Air-Igor git-practice % cd gitlab-ci-homework
igorkolyaday@MacBook-Air-Igor gitlab-ci-homework % code .
zsh: command not found: code
igorkolyaday@MacBook-Air-Igor gitlab-ci-homework % chmod +x 04.GIT.GitLab/hello.py
igorkolyaday@MacBook-Air-Igor gitlab-ci-homework % chmod +x 04.GIT.GitLab/scripts/check_sites.sh
igorkolyaday@MacBook-Air-Igor gitlab-ci-homework % git add .
igorkolyaday@MacBook-Air-Igor gitlab-ci-homework % git commit -m "Add 04.GIT.GitLab: scripts, Dockerfile, pipeline"
[main 6b4d7c9] Add 04.GIT.GitLab: scripts, Dockerfile, pipeline
 6 files changed, 23 insertions(+)
 create mode 100644 .gitlab-ci.yml
 create mode 100644 04.GIT.GitLab/Dockerfile
 create mode 100644 04.GIT.GitLab/README.md
 create mode 100755 04.GIT.GitLab/hello.py
 create mode 100644 04.GIT.GitLab/index.html
 create mode 100755 04.GIT.GitLab/scripts/check_sites.sh
igorkolyaday@MacBook-Air-Igor gitlab-ci-homework % git push origin main
warning: redirecting to https://gitlab.com/DOBRY-MUZYKANT/gitlab-ci-homework.git/
Enumerating objects: 10, done.
Counting objects: 100% (10/10), done.
Delta compression using up to 10 threads
Compressing objects: 100% (6/6), done.
Writing objects: 100% (9/9), 1.10 KiB | 1.10 MiB/s, done.
Total 9 (delta 0), reused 0 (delta 0), pack-reused 0 (from 0)
remote: GitLab: You are not allowed to push code to protected branches on this project.
To https://gitlab.com/DOBRY-MUZYKANT/gitlab-ci-homework
 ! [remote rejected] main -> main (pre-receive hook declined)
error: failed to push some refs to 'https://gitlab.com/DOBRY-MUZYKANT/gitlab-ci-homework'
igorkolyaday@MacBook-Air-Igor gitlab-ci-homework % git checkout -b feature/04-git-gitlab                           
Switched to a new branch 'feature/04-git-gitlab'
igorkolyaday@MacBook-Air-Igor gitlab-ci-homework % git push origin feature/04-git-gitlab
warning: redirecting to https://gitlab.com/DOBRY-MUZYKANT/gitlab-ci-homework.git/
Enumerating objects: 10, done.
Counting objects: 100% (10/10), done.
Delta compression using up to 10 threads
Compressing objects: 100% (6/6), done.
Writing objects: 100% (9/9), 1.10 KiB | 1.10 MiB/s, done.
Total 9 (delta 0), reused 0 (delta 0), pack-reused 0 (from 0)
remote: 
remote: To create a merge request for feature/04-git-gitlab, visit:
remote:   https://gitlab.com/DOBRY-MUZYKANT/gitlab-ci-homework/-/merge_requests/new?merge_request%5Bsource_branch%5D=feature%2F04-git-gitlab
remote: 
To https://gitlab.com/DOBRY-MUZYKANT/gitlab-ci-homework
 * [new branch]      feature/04-git-gitlab -> feature/04-git-gitlab
igorkolyaday@MacBook-Air-Igor gitlab-ci-homework % git branch
* feature/04-git-gitlab
  main
igorkolyaday@MacBook-Air-Igor gitlab-ci-homework % git add .
igorkolyaday@MacBook-Air-Igor gitlab-ci-homework % git commit -m "Add pipeline configuration and scripts"
[feature/04-git-gitlab 27df024] Add pipeline configuration and scripts
 1 file changed, 96 insertions(+)
igorkolyaday@MacBook-Air-Igor gitlab-ci-homework % git push origin feature/04-git-gitlab
warning: redirecting to https://gitlab.com/DOBRY-MUZYKANT/gitlab-ci-homework.git/
Enumerating objects: 5, done.
Counting objects: 100% (5/5), done.
Delta compression using up to 10 threads
Compressing objects: 100% (3/3), done.
Writing objects: 100% (3/3), 1.15 KiB | 1.15 MiB/s, done.
Total 3 (delta 0), reused 0 (delta 0), pack-reused 0 (from 0)
remote: 
remote: To create a merge request for feature/04-git-gitlab, visit:
remote:   https://gitlab.com/DOBRY-MUZYKANT/gitlab-ci-homework/-/merge_requests/new?merge_request%5Bsource_branch%5D=feature%2F04-git-gitlab
remote: 
To https://gitlab.com/DOBRY-MUZYKANT/gitlab-ci-homework
   6b4d7c9..27df024  feature/04-git-gitlab -> feature/04-git-gitlab
igorkolyaday@MacBook-Air-Igor gitlab-ci-homework % git add .                                             
igorkolyaday@MacBook-Air-Igor gitlab-ci-homework % git commit -m "Add pipeline configuration and scripts 2.0"
[feature/04-git-gitlab c3b2ca5] Add pipeline configuration and scripts 2.0
 1 file changed, 2 insertions(+), 2 deletions(-)
igorkolyaday@MacBook-Air-Igor gitlab-ci-homework % git push origin feature/04-git-gitlab                     
warning: redirecting to https://gitlab.com/DOBRY-MUZYKANT/gitlab-ci-homework.git/
Enumerating objects: 5, done.
Counting objects: 100% (5/5), done.
Delta compression using up to 10 threads
Compressing objects: 100% (3/3), done.
Writing objects: 100% (3/3), 390 bytes | 390.00 KiB/s, done.
Total 3 (delta 1), reused 0 (delta 0), pack-reused 0 (from 0)
remote: Resolving deltas: 100% (1/1), completed with 1 local object.
remote: 
remote: To create a merge request for feature/04-git-gitlab, visit:
remote:   https://gitlab.com/DOBRY-MUZYKANT/gitlab-ci-homework/-/merge_requests/new?merge_request%5Bsource_branch%5D=feature%2F04-git-gitlab
remote: 
To https://gitlab.com/DOBRY-MUZYKANT/gitlab-ci-homework
   27df024..c3b2ca5  feature/04-git-gitlab -> feature/04-git-gitlab
igorkolyaday@MacBook-Air-Igor gitlab-ci-homework % git add .gitlab-ci.yml
igorkolyaday@MacBook-Air-Igor gitlab-ci-homework % git commit -m "Fix notify job"
[feature/04-git-gitlab bdbe206] Fix notify job
 1 file changed, 1 insertion(+)
igorkolyaday@MacBook-Air-Igor gitlab-ci-homework % git push origin feature/04-git-gitlab
warning: redirecting to https://gitlab.com/DOBRY-MUZYKANT/gitlab-ci-homework.git/
Enumerating objects: 5, done.
Counting objects: 100% (5/5), done.
Delta compression using up to 10 threads
Compressing objects: 100% (3/3), done.
Writing objects: 100% (3/3), 398 bytes | 398.00 KiB/s, done.
Total 3 (delta 1), reused 0 (delta 0), pack-reused 0 (from 0)
remote: Resolving deltas: 100% (1/1), completed with 1 local object.
remote: 
remote: To create a merge request for feature/04-git-gitlab, visit:
remote:   https://gitlab.com/DOBRY-MUZYKANT/gitlab-ci-homework/-/merge_requests/new?merge_request%5Bsource_branch%5D=feature%2F04-git-gitlab
remote: 
To https://gitlab.com/DOBRY-MUZYKANT/gitlab-ci-homework
   c3b2ca5..bdbe206  feature/04-git-gitlab -> feature/04-git-gitlab
igorkolyaday@MacBook-Air-Igor gitlab-ci-homework % git add .                                                 
igorkolyaday@MacBook-Air-Igor gitlab-ci-homework % git commit -m "Fix notify job"       
[feature/04-git-gitlab 911a40c] Fix notify job
 1 file changed, 1 deletion(-)
igorkolyaday@MacBook-Air-Igor gitlab-ci-homework % git push origin feature/04-git-gitlab
warning: redirecting to https://gitlab.com/DOBRY-MUZYKANT/gitlab-ci-homework.git/
Enumerating objects: 5, done.
Counting objects: 100% (5/5), done.
Delta compression using up to 10 threads
Compressing objects: 100% (3/3), done.
Writing objects: 100% (3/3), 354 bytes | 354.00 KiB/s, done.
Total 3 (delta 1), reused 0 (delta 0), pack-reused 0 (from 0)
remote: Resolving deltas: 100% (1/1), completed with 1 local object.
remote: 
remote: To create a merge request for feature/04-git-gitlab, visit:
remote:   https://gitlab.com/DOBRY-MUZYKANT/gitlab-ci-homework/-/merge_requests/new?merge_request%5Bsource_branch%5D=feature%2F04-git-gitlab
remote: 
To https://gitlab.com/DOBRY-MUZYKANT/gitlab-ci-homework
   bdbe206..911a40c  feature/04-git-gitlab -> feature/04-git-gitlab
igorkolyaday@MacBook-Air-Igor gitlab-ci-homework % git add .                            
igorkolyaday@MacBook-Air-Igor gitlab-ci-homework % git commit -m "Fix notify job v3.0"  
[feature/04-git-gitlab 490f3d3] Fix notify job v3.0
 1 file changed, 6 insertions(+), 7 deletions(-)
igorkolyaday@MacBook-Air-Igor gitlab-ci-homework % git push origin feature/04-git-gitlab
warning: redirecting to https://gitlab.com/DOBRY-MUZYKANT/gitlab-ci-homework.git/
Enumerating objects: 5, done.
Counting objects: 100% (5/5), done.
Delta compression using up to 10 threads
Compressing objects: 100% (3/3), done.
Writing objects: 100% (3/3), 439 bytes | 439.00 KiB/s, done.
Total 3 (delta 1), reused 0 (delta 0), pack-reused 0 (from 0)
remote: Resolving deltas: 100% (1/1), completed with 1 local object.
remote: 
remote: To create a merge request for feature/04-git-gitlab, visit:
remote:   https://gitlab.com/DOBRY-MUZYKANT/gitlab-ci-homework/-/merge_requests/new?merge_request%5Bsource_branch%5D=feature%2F04-git-gitlab
remote: 
To https://gitlab.com/DOBRY-MUZYKANT/gitlab-ci-homework
   911a40c..490f3d3  feature/04-git-gitlab -> feature/04-git-gitlab
igorkolyaday@MacBook-Air-Igor gitlab-ci-homework % git add .                            
igorkolyaday@MacBook-Air-Igor gitlab-ci-homework % git commit -m "Fix notify job v4.0 (changed curl)"
On branch feature/04-git-gitlab
nothing to commit, working tree clean
igorkolyaday@MacBook-Air-Igor gitlab-ci-homework % git add .gitlab-ci.yml
igorkolyaday@MacBook-Air-Igor gitlab-ci-homework % git commit -m "Fix curl formatting in notify job"
On branch feature/04-git-gitlab
nothing to commit, working tree clean
igorkolyaday@MacBook-Air-Igor gitlab-ci-homework % git push origin feature/04-git-gitlab
warning: redirecting to https://gitlab.com/DOBRY-MUZYKANT/gitlab-ci-homework.git/
Everything up-to-date
igorkolyaday@MacBook-Air-Igor gitlab-ci-homework % git add .gitlab-ci.yml
igorkolyaday@MacBook-Air-Igor gitlab-ci-homework % git commit -m "Final working pipeline configuration"
[feature/04-git-gitlab a6bdaaa] Final working pipeline configuration
 1 file changed, 3 insertions(+), 1 deletion(-)
igorkolyaday@MacBook-Air-Igor gitlab-ci-homework % git push origin feature/04-git-gitlab
warning: redirecting to https://gitlab.com/DOBRY-MUZYKANT/gitlab-ci-homework.git/
Enumerating objects: 5, done.
Counting objects: 100% (5/5), done.
Delta compression using up to 10 threads
Compressing objects: 100% (3/3), done.
Writing objects: 100% (3/3), 377 bytes | 377.00 KiB/s, done.
Total 3 (delta 1), reused 0 (delta 0), pack-reused 0 (from 0)
remote: Resolving deltas: 100% (1/1), completed with 1 local object.
remote: 
remote: To create a merge request for feature/04-git-gitlab, visit:
remote:   https://gitlab.com/DOBRY-MUZYKANT/gitlab-ci-homework/-/merge_requests/new?merge_request%5Bsource_branch%5D=feature%2F04-git-gitlab
remote: 
To https://gitlab.com/DOBRY-MUZYKANT/gitlab-ci-homework
   490f3d3..a6bdaaa  feature/04-git-gitlab -> feature/04-git-gitlab
igorkolyaday@MacBook-Air-Igor gitlab-ci-homework % git add .gitlab-ci.yml
igorkolyaday@MacBook-Air-Igor gitlab-ci-homework % git commit -m "Fix YAML syntax error in notify job"

[feature/04-git-gitlab 2806dd5] Fix YAML syntax error in notify job
 1 file changed, 1 insertion(+), 5 deletions(-)
igorkolyaday@MacBook-Air-Igor gitlab-ci-homework % git push origin feature/04-git-gitlab
warning: redirecting to https://gitlab.com/DOBRY-MUZYKANT/gitlab-ci-homework.git/
Enumerating objects: 5, done.
Counting objects: 100% (5/5), done.
Delta compression using up to 10 threads
Compressing objects: 100% (3/3), done.
Writing objects: 100% (3/3), 389 bytes | 389.00 KiB/s, done.
Total 3 (delta 1), reused 0 (delta 0), pack-reused 0 (from 0)
remote: Resolving deltas: 100% (1/1), completed with 1 local object.
remote: 
remote: To create a merge request for feature/04-git-gitlab, visit:
remote:   https://gitlab.com/DOBRY-MUZYKANT/gitlab-ci-homework/-/merge_requests/new?merge_request%5Bsource_branch%5D=feature%2F04-git-gitlab
remote: 
To https://gitlab.com/DOBRY-MUZYKANT/gitlab-ci-homework
   a6bdaaa..2806dd5  feature/04-git-gitlab -> feature/04-git-gitlab
igorkolyaday@MacBook-Air-Igor gitlab-ci-homework % git add .gitlab-ci.yml
igorkolyaday@MacBook-Air-Igor gitlab-ci-homework % git commit -m "Fix curl syntax with block scalar"
[feature/04-git-gitlab c544b4b] Fix curl syntax with block scalar
 1 file changed, 6 insertions(+), 2 deletions(-)
igorkolyaday@MacBook-Air-Igor gitlab-ci-homework % git push origin feature/04-git-gitlab
warning: redirecting to https://gitlab.com/DOBRY-MUZYKANT/gitlab-ci-homework.git/
Enumerating objects: 5, done.
Counting objects: 100% (5/5), done.
Delta compression using up to 10 threads
Compressing objects: 100% (3/3), done.
Writing objects: 100% (3/3), 417 bytes | 417.00 KiB/s, done.
Total 3 (delta 1), reused 0 (delta 0), pack-reused 0 (from 0)
remote: Resolving deltas: 100% (1/1), completed with 1 local object.
remote: 
remote: To create a merge request for feature/04-git-gitlab, visit:
remote:   https://gitlab.com/DOBRY-MUZYKANT/gitlab-ci-homework/-/merge_requests/new?merge_request%5Bsource_branch%5D=feature%2F04-git-gitlab
remote: 
To https://gitlab.com/DOBRY-MUZYKANT/gitlab-ci-homework
   2806dd5..c544b4b  feature/04-git-gitlab -> feature/04-git-gitlab
igorkolyaday@MacBook-Air-Igor gitlab-ci-homework % git add .gitlab-ci.yml
igorkolyaday@MacBook-Air-Igor gitlab-ci-homework % git commit -m "HW1: intentionally fail build"
[feature/04-git-gitlab b81c4d8] HW1: intentionally fail build
 1 file changed, 2 insertions(+)
igorkolyaday@MacBook-Air-Igor gitlab-ci-homework % git push origin main
warning: redirecting to https://gitlab.com/DOBRY-MUZYKANT/gitlab-ci-homework.git/
Total 0 (delta 0), reused 0 (delta 0), pack-reused 0 (from 0)
remote: GitLab: You are not allowed to push code to protected branches on this project.
To https://gitlab.com/DOBRY-MUZYKANT/gitlab-ci-homework
 ! [remote rejected] main -> main (pre-receive hook declined)
error: failed to push some refs to 'https://gitlab.com/DOBRY-MUZYKANT/gitlab-ci-homework'
igorkolyaday@MacBook-Air-Igor gitlab-ci-homework % git push origin feature/04-git-gitlab    
warning: redirecting to https://gitlab.com/DOBRY-MUZYKANT/gitlab-ci-homework.git/
Enumerating objects: 5, done.
Counting objects: 100% (5/5), done.
Delta compression using up to 10 threads
Compressing objects: 100% (3/3), done.
Writing objects: 100% (3/3), 399 bytes | 399.00 KiB/s, done.
Total 3 (delta 1), reused 0 (delta 0), pack-reused 0 (from 0)
remote: Resolving deltas: 100% (1/1), completed with 1 local object.
remote: 
remote: To create a merge request for feature/04-git-gitlab, visit:
remote:   https://gitlab.com/DOBRY-MUZYKANT/gitlab-ci-homework/-/merge_requests/new?merge_request%5Bsource_branch%5D=feature%2F04-git-gitlab
remote: 
To https://gitlab.com/DOBRY-MUZYKANT/gitlab-ci-homework
   c544b4b..b81c4d8  feature/04-git-gitlab -> feature/04-git-gitlab
igorkolyaday@MacBook-Air-Igor gitlab-ci-homework % git add .gitlab-ci.yml                       
igorkolyaday@MacBook-Air-Igor gitlab-ci-homework % git commit -m "Restored everything to its original state after completing the first task."
[feature/04-git-gitlab b9049b7] Restored everything to its original state after completing the first task.
 1 file changed, 1 deletion(-)
igorkolyaday@MacBook-Air-Igor gitlab-ci-homework % git push origin feature/04-git-gitlab
warning: redirecting to https://gitlab.com/DOBRY-MUZYKANT/gitlab-ci-homework.git/
Enumerating objects: 5, done.
Counting objects: 100% (5/5), done.
Delta compression using up to 10 threads
Compressing objects: 100% (3/3), done.
Writing objects: 100% (3/3), 400 bytes | 400.00 KiB/s, done.
Total 3 (delta 1), reused 0 (delta 0), pack-reused 0 (from 0)
remote: Resolving deltas: 100% (1/1), completed with 1 local object.
remote: 
remote: To create a merge request for feature/04-git-gitlab, visit:
remote:   https://gitlab.com/DOBRY-MUZYKANT/gitlab-ci-homework/-/merge_requests/new?merge_request%5Bsource_branch%5D=feature%2F04-git-gitlab
remote: 
To https://gitlab.com/DOBRY-MUZYKANT/gitlab-ci-homework
   b81c4d8..b9049b7  feature/04-git-gitlab -> feature/04-git-gitlab >
   <img width="894" height="361" alt="Снимок экрана — 2026-12-04 в 20 02 13" src="https://github.com/user-attachments/assets/ac3fe6a2-ae98-4cc2-aea2-2263d250d128" />
