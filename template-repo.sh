#!/bin/bash

echo "=== Template Repo Generator CLI ==="

read -p "Enter Project Name: " PROJECT_NAME
read -p "Enter GitHub Username: " USERNAME
read -p "Enter License (MIT/Apache-2.0/GPL-3.0/None): " LICENSE
read -p "Enter your GitHub Personal Access Token: " TOKEN

# Make project directory
mkdir "$PROJECT_NAME"
cd "$PROJECT_NAME" || exit

# Initialize git
git init -q

# Add basic files
echo "# $PROJECT_NAME" > README.md

if [ "$LICENSE" != "None" ]; then
    curl -s https://raw.githubusercontent.com/github/gitignore/main/$LICENSE.txt -o LICENSE 2>/dev/null || \
    echo "$LICENSE License" > LICENSE
fi

# Add CI/CD workflow if required
read -p "Do you want to add GitHub Actions CI workflow? (y/n): " CI
if [ "$CI" == "y" ]; then
    mkdir -p .github/workflows
    cat <<EOL > .github/workflows/ci.yml
name: CI
on: [push]
jobs:
  build:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v3
      - name: Run a one-line script
        run: echo "Hello, CI/CD!"
EOL
    echo "✔ CI/CD workflow added."
fi

# GitHub API: Create repository
echo "Creating repository on GitHub..."
RESPONSE=$(curl -s -o /dev/null -w "%{http_code}" \
  -H "Authorization: token $TOKEN" \
  -d "{\"name\":\"$PROJECT_NAME\"}" \
  https://api.github.com/user/repos)

if [ "$RESPONSE" -eq 201 ]; then
    echo "✔ Repository created successfully."
else
    echo "❌ Failed to create repository (HTTP $RESPONSE)."
    exit 1
fi

# Add, commit, and push
git add .
git commit -m "Initial commit" >/dev/null
git branch -M main
git remote add origin "https://$USERNAME:$TOKEN@github.com/$USERNAME/$PROJECT_NAME.git"
git push -u origin main

echo "✔ Repository pushed to GitHub."
echo "=== Done! Project '$PROJECT_NAME' created. ==="
