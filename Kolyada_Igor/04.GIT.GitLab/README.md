CI/CD Pipeline Implementation Report

Stack: macOS, VS Code, zsh, GitLab CI/CD
Repository: https://gitlab.com/DOBRY-MUZYKANT/gitlab-ci-homework
Target Branch: main (via feature/04-git-gitlab MR)
Project Structure

All source files and scripts are located in the 04.GIT.GitLab/ directory to comply with naming conventions (no Cyrillic, no spaces). The main pipeline definition .gitlab-ci.yml is placed at the repository root.
Implementation Details
HW1: Basic Pipeline & Parallel Execution

    Script: Created hello.py.

    Stages: Configured build and test.

    Jobs:

        build-hello runs Python in python:3.12-slim.

        test-curl and test-nc are placed in the same test stage, forcing parallel execution on different network utilities.

    Validation: Verified failure propagation by intentionally introducing exit 1 in the build stage. The test stage was skipped as expected.

HW2: Artifacts, Rules & DAG (needs)

    Script: Created check_sites.sh to probe 3 URLs and write results to report.txt.

    Artifacts: Configured on check-sites with when: always and expire_in: 1 week.

    DAG: Job read-report uses needs: [check-sites] with artifacts: true to bypass stage waiting and consume the artifact immediately upon upstream completion.

    Rules: Restricted jobs to $CI_PIPELINE_SOURCE == "push" and "merge_request_event".

    Validation: Confirmed artifact download via GitLab UI and successful cat report.txt execution in the downstream job.

HW3: Rootless Docker Build (Kaniko)

    Dockerfile: Simple nginx:1.27-alpine with custom index.html.

    Job: build-image uses gcr.io/kaniko-project/executor:v1.23.2-debug to avoid Docker-in-Docker (dind) privileged requirements.

    Auth: Generated /kaniko/.docker/config.json dynamically using predefined $CI_REGISTRY_* variables.

    Tags: Pushed dual tags: $CI_COMMIT_SHORT_SHA and latest.

    Rules: Restricted to default branch ($CI_COMMIT_BRANCH == $CI_DEFAULT_BRANCH).

    Validation: Verified image push in Deploy -> Container Registry.
    Troubleshooting & Resolutions

    Git 403 Forbidden on Clone: GitLab requires a Personal Access Token (PAT) for HTTPS, not an account password. Resolved by generating a PAT (read_repository, write_repository) and configuring git config --global credential.helper osxkeychain.

    GitLab Pre-receive hook declined (Protected Branch): main is protected from direct pushes. Resolved by switching to a feature branch and creating a Merge Request.

    check-sites Job Failure: The curlimages/curl image lacks apk and bash. Resolved by switching the base image to alpine:latest and running apk add --no-cache curl bash.

    YAML Parsing Error (mapping values are not allowed): Unescaped colons inside the curl JSON payload broke the YAML parser. Resolved by using a YAML literal block scalar (|) and formatting the curl command across multiple lines with trailing backslashes (\).

    Empty Env Var in Pipeline: The $NOTIFY_WEBHOOK_URL variable was resolving to an empty string. Root cause: the Protect variable flag was checked, meaning GitLab only injects it into pipelines running on protected branches (e.g., main). Resolved by unchecking the flag.

Conclusion

The CI/CD pipeline is fully operational and handles parallel testing, artifact passing, rootless Docker builds, and masked webhook notifications. All changes have been successfully merged into main via Merge Request.
