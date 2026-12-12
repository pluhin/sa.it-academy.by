##  Task1
> created project https://gitlab.com/RadevichAnatoliy1/first-gitlab-pipeline
```bash
cd ~
git clone https://gitlab.com/RadevichAnatoliy1/first-gitlab-pipeline 04.GIT.Gitlab
cd 04.GIT.Gitlab/
touch hello.sh
nano hello.sh 
```
> text in hello.sh
> #!/bin/bash
> echo "Hello, GitLab CI!"
```bash
touch .gitlab-ci.yml
nano .gitlab-ci.yml
```
> Code in .gitlab-ci.yml
>image: alpine:latest
>
>stages:
>  - build
>  - test
>
># Task on build stage
>build_job:
>  stage: build
>  before_script:
>    - apk add --no-cache bash
>  script:
>    - bash hello.sh
>
># The first parallel task on test stage
>test_curl:
>  stage: test
>  before_script:
>    - apk add --no-cache curl
>  script:
>    - curl -I https://gitlab.com
>
># The second parallel task on test stage
>test_nc:
>  stage: test
>  before_script:
>    - apk add --no-cache netcat-openbsd
>  script:
>    - nc -zv gitlab.com 443

```bash
git add .
git commit -m "Added CI"
git push
```

> visit https://gitlab.com/RadevichAnatoliy1/first-gitlab-pipeline/-/pipelines
> https://gitlab.com/RadevichAnatoliy1/first-gitlab-pipeline/-/pipelines/3166266241
> click on build_job
> visit https://gitlab.com/RadevichAnatoliy1/first-gitlab-pipeline/-/jobs/18733543853
> string 46 - Job succeeded

> **Imitation of error**
```bash
nano .gitlab-ci.yml
```

> in file .gitlab-ci.yml add "exit 1" in text
>...
>  script:
>    - bash hello.sh
>exit 1
>...

```bash
git commit -am "Break build stage" && git push
```
> visit https://gitlab.com/RadevichAnatoliy1/first-gitlab-pipeline/-/pipelines
> status Failed
> https://gitlab.com/RadevichAnatoliy1/first-gitlab-pipeline/-/pipelines/3166342144
> push button "Go to the pipeline editor"
> underlined string 14 with text "exit 1"

> **Fix of error**
```bash
nano .gitlab-ci.yml
```
> in file .gitlab-ci.yml add "exit 1" in text
>...
>  script:
>    - bash hello.sh
>...

```bash
git commit -am "Fix build stage" && git push
```

>visit https://gitlab.com/RadevichAnatoliy1/first-gitlab-pipeline/-/pipelines
>status Passed

## Task2
```bash
cd 04.GIT.Gitlab/
nano .gitlab-ci.yml
```
>rewrite text in .gitlab.com.yml

>image: alpine:latest
>
>stages:
>  - build
>  - test
>  - report
>
># Default rules: Push and Merge Request
>.default_rules: &default_rules
>  rules:
>    - if: $CI_PIPELINE_SOURCE == "push"
>    - if: $CI_PIPELINE_SOURCE == "merge_request_event"
>
>build_job:
>  stage: build
>  <<: *default_rules
>  before_script:
>    - apk add --no-cache bash
>  script:
>    - bash hello.sh
>
># Task1 - Check existing of 3 sites and create file report.txt
>check_websites:
>  stage: test
>  <<: *default_rules
>  before_script:
>    - apk add --no-cache curl
>  script:
>    - touch report.txt
>    - |
>      for site in https://gitlab.com https://google.com https://this-site-does-not-exist-12345.com; do
>        if ! curl -s --head --fail --max-time 5 "$site" > /dev/null; then
>          echo "$site is UNREACHABLE" >> report.txt
>        fi
>      done
>    - |
>      if [ ! -s report.txt ]; then
>        echo "All websites are reachable" > report.txt
>      fi
>  # Task2 - Publishing file report.txt as artifact
>  artifacts:
>    paths:
>      - report.txt
>    when: always
>    expire_in: 1 week
>
># The second parallel task on test stage (show how *needs* work)
>slow_test:
>  stage: test
>  <<: *default_rules
>  script:
>    - echo "Running slow test..."
>    - sleep 20
>
># Task 3 - Read artifact (file report.txt)
>read_report:
>  stage: report
>  <<: *default_rules
>  # Task 4. Launch after *check_websites*, without awaiting *slow_test*
>  needs:
>    - job: check_websites
>      artifacts: true
>  script:
>    - echo "=== Report Content ==="
>    - cat report.txt
```bash
cd ~/04.GIT.Gitlab
git commit -am "Homework 2: add artifacts, needs and rules"
git push
```
> visit https://gitlab.com/RadevichAnatoliy1/first-gitlab-pipeline/-/pipelines/3166558143
> I saw orded of execution:
> 1) build - build_job
> 2) test - check_websites, slow_test
> 3) report - read_report
> Downloaded artifact report.txt (in https://gitlab.com/RadevichAnatoliy1/first-gitlab-pipeline/-/pipelines)
> report.txt has text "https://this-site-does-not-exist-12345.com is UNREACHABLE"


## Task3
> Create index.html
```bash
cd ~/04.GIT.Gitlab
cat << 'EOF' > index.html
<!DOCTYPE html>
<html>
<head><title>GitLab CI Docker</title></head>
<body>
  <h1>Hello from Docker built by GitLab CI and Kaniko!</h1>
</body>
</html>
EOF
```
> Create Dockerfile
```bash
cat << 'EOF' > Dockerfile
FROM nginx:alpine
COPY index.html /usr/share/nginx/html/index.html
EOF
```

>rewrite text in .gitlab.com.yml

>image: alpine:latest
>
>stages:
>  - build
>  - test
>  - report
>  - docker
>
>.default_rules: &default_rules
>  rules:
>    - if: $CI_PIPELINE_SOURCE == "push"
>    - if: $CI_PIPELINE_SOURCE == "merge_request_event"
>
>build_job:
>  stage: build
>  <<: *default_rules
>  before_script:
>    - apk add --no-cache bash
>  script:
>    - bash hello.sh
>
>check_websites:
>  stage: test
>  <<: *default_rules
>  before_script:
>    - apk add --no-cache curl
>  script:
>    - touch report.txt
>    - |
>      for site in https://gitlab.com https://google.com https://this-site-does-not-exist-12345.com; do
>        if ! curl -s --head --fail --max-time 5 "$site" > /dev/null; then
>          echo "$site is UNREACHABLE" >> report.txt
>        fi
>      done
>    - |
>      if [ ! -s report.txt ]; then
>        echo "All websites are reachable" > report.txt
>      fi
>  artifacts:
>    paths:
>      - report.txt
>    when: always
>    expire_in: 1 week
>
>read_report:
>  stage: report
>  <<: *default_rules
>  needs:
>    - job: check_websites
>      artifacts: true
>  script:
>    - echo "=== Report Content ==="
>    - cat report.txt
>
># --- Task 3: Building and push Docker-image with Kaniko ---
>build_docker_image:
>  stage: docker
>  image:
>    name: gcr.io/kaniko-project/executor:v1.23.2-debug
>    entrypoint: [""]
>  # Limitation: run only for the default branch (usually branch *main*)
>  rules:
>    - if: $CI_COMMIT_BRANCH == $CI_DEFAULT_BRANCH
>  script:
>    # Configuring authorization in GitLab Container Registry
>    - mkdir -p /kaniko/.docker
>    - echo "{\"auths\":{\"${CI_REGISTRY}\":{\"auth\":\"$(printf "%s:%s" "${CI_REGISTRY_USER}" "${CI_REGISTRY_PASSWORD}" | base64 | tr -d '\n')\"}}}" > /kaniko/.docker/config.json
>    # Building and publishing an image with two tags simultaneously ($CI_COMMIT_SHORT_SHA and latest)
>    - >-
>      /kaniko/executor
>      --context "${CI_PROJECT_DIR}"
>      --dockerfile "${CI_PROJECT_DIR}/Dockerfile"
>      --destination "${CI_REGISTRY_IMAGE}:${CI_COMMIT_SHORT_SHA}"
>      --destination "${CI_REGISTRY_IMAGE}:latest"

```bash
git add Dockerfile index.html .gitlab-ci.yml
git commit -m "Homework 3: build and push Docker image with kaniko"
git push
```

> visit https://gitlab.com/RadevichAnatoliy1/first-gitlab-pipeline
> left menu - Deploy - Container registry (https://gitlab.com/RadevichAnatoliy1/first-gitlab-pipeline/container_registry/)
> There is *first-gitlab-pipeline* image with 2 tags
