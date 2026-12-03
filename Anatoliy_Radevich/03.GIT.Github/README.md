## Task 1
> Created repository https://github.com/AnatoliyRadevich1/03.GIT.GitHub
```bash
cd /home/user/
sudo mkdir 03.Git.GitHub
cd 03.Git.GitHub
sudo touch hello.js
```
> Write code console.log("Hello, GitHub Actions!");

```bash
sudo mkdir -p .github/workflows/
cd .github/workflows/
sudo touch hello.yml
sudo nano hello.yml
```
> Write code to hello.yml
> Used https://github.com/actions/upload-artifact/tree/main for building yaml-code

```yaml
name: Run Hello Script

on:
  push:
    branches:
      - main

jobs:
  run-script:
    runs-on: ubuntu-latest

    steps:
      - name: Checkout repository code
        uses: actions/checkout@v4

      - name: Set up Node.js
        uses: actions/setup-node@v4
        with:
          node-version: '20'

      - name: Run hello.js
        run: node hello.js
```
> hello.yml was filled in info

```bash
cd /home/user/03.Git.GitHub
sudo git init
sudo chown -R $USER:$USER ~/03.Git.GitHub
git branch -M main
git add .
git commit -m "Added script-file hello.js and GitHub Actions workflow"
git remote add origin https://github.com/AnatoliyRadevich1/03.GIT.GitHub
git pull origin main --allow-unrelated-histories --no-rebase
```
> *Ctrl+O* and *Ctrl+X*
```bash
git push -u origin main
``` 
> Opened https://github.com/AnatoliyRadevich1/03.GIT.GitHub
> Tab "Actions" (on the top of repository)
> I don't see my 
> Work on mistakes ()
```bash
cd ~/03.Git.GitHub
mkdir -p .github/workflows
mv .github.workflows/hello.yml .github/workflows/hello.yml
rmdir .github.workflows
git add -A
git commit -m "Move hello.yml to .github/workflows"
git push origin main
```
> End of work on mistakes

> Opened https://github.com/AnatoliyRadevich1/03.GIT.GitHub
> Tab "Actions" (on the top of repository)
> Select my commit ("Move hello.yml to .github/workflows") run-script -> Run hello.js -> visible text "Hello, GitHub Actions!"

## Task2
> Created repository https://github.com/AnatoliyRadevich1/03.GIT.GitHub.H2
```bash
cd /home/user
sudo mkdir 03.Git.GitHub.H2
cd 03.Gi.GitHub.H2
sudo chown -R $USER:$USER ~/03.Git.GitHub.H2
git init
git branch -M main
git remote add origin https://github.com/AnatoliyRadevich1/03.GIT.GitHub.H2.git

echo "## Task2" > README.md
git add README.md
git commit -m "Add README.md"
git push -u origin main
```
> Created JS-file calculator.js (touch calculator.js))
```bash
cat << 'EOF' > calculator.js
function add(a, b) {
  return a + b;
}

function subtract(a, b) {
  return a - b;
}

function multiply(a, b) {
  return a * b;
}

function divide(a, b) {
  if (b === 0) {
    throw new Error('Division by zero is prohibited');
  }
  return a / b;
}

module.exports = { add, subtract, multiply, divide };
EOF
```
> Created unit-test JS-file (touch calculator.test.js)
```bash
cat << 'EOF' > calculator.test.js
const test = require('node:test');
const assert = require('node:assert/strict');
const { add, subtract, multiply, divide } = require('./calculator');

test('Add two numbers correctly', () => {
  assert.equal(add(2, 3), 5);
  assert.equal(add(-1, 1), 0);
});

test('Subtract two numbers correctly', () => {
  assert.equal(subtract(5, 3), 2);
  assert.equal(subtract(0, 4), -4);
});

test('Multiply two numbers correctly', () => {
  assert.equal(multiply(3, 4), 12);
  assert.equal(multiply(-2, 5), -10);
  assert.equal(multiply(0, 100), 0);
});

test('Divide two numbers correctly', () => {
  assert.equal(divide(10, 2), 5);
  assert.equal(divide(-9, 3), -3);
});

test('throws an error when dividing by zero', () => {
  assert.throws(() => divide(10, 0), {
    message: 'Division by zero is prohibited'
  });
});
EOF
```
> Created workflow (touch .github/workflows/tests/yml)
```bash
mkdir -p .github/workflows

cat << 'EOF' > .github/workflows/tests.yml
name: Run JS Unit Tests

on:
  push:
    branches: [ main ]

jobs:
  test:
    runs-on: ubuntu-latest

    steps:
      - name: Checkout repository
        uses: actions/checkout@v4

      - name: Set up Node.js
        uses: actions/setup-node@v4
        with:
          node-version: '20'

      - name: Run unit tests
        run: node --test
EOF
```
> Pushed to GitHub
```bash
git add calculator.js calculator.test.js .github/workflows/tests.yml
git commit -m "Add calculator, unit tests, and GitHub Actions workflow"
git push
```
> Checked workflow. Succeed
> Opened https://github.com/AnatoliyRadevich1/03.GIT.GitHub.H2 ->
> Tab "Actions" (on the top of repository) ->
> Select my commit ("Add calculator, unit tests, and GitHub Actions workflow")


## Preparation to Pull request
```bash
cd /home/user/sa.it-academy.by/Anatoliy_Radevich/
mkdir 03.GIT.Github
cp /home/user/03.Git.GitHub/hello.js /home/user/sa.it-academy.by/Anatoliy_Radevich/03.GIT.Github
cp /home/user/03.Git.GitHub/README.md /home/user/sa.it-academy.by/Anatoliy_Radevich/03.GIT.Github
cp /home/user/03.Git.GitHub.H2/calculator.js /home/user/sa.it-academy.by/Anatoliy_Radevich/03.GIT.Github
cp /home/user/03.Git.GitHub.H2/calculator.test.js /home/user/sa.it-academy.by/Anatoliy_Radevich/03.GIT.Github
cd /home/user/sa.it-academy.by/Anatoliy_Radevich/03.GIT.Github/
>Edited README.md
cd /home/user/sa.it-academy.by/
git checkout md-sa2-37-26
git add Anatoliy_Radevich/03.GIT.Github
git commit -m "Added hello.js, calculator.js, calculator.test.js, README.md"
git push origin md-sa2-37-26
```
