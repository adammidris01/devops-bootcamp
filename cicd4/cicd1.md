# CI/CD 1 - Workflow, Job & GitHub Pages

## 1. What is CI/CD?
CI/CD stands for Continuous Integration and Continuous Delivery/Deployment.

- Continuous Integration (CI): Automatically checks and tests code changes.
- Continuous Delivery (CD): Prepares code for deployment.
- Continuous Deployment: Automatically deploys code after successful checks.

## 2. What is GitHub Actions?
GitHub Actions is a CI/CD automation platform built into GitHub.
It allows developers to automate workflows such as testing and deployment.

## 3. Workflow
A workflow is an automated process defined in a YAML file.

Workflow files are stored inside:
.github/workflows/

Example:
deploy.yaml

## 4. Job
A job is a group of steps inside a workflow.
Each job runs on a runner.

## 5. Step
A step is an individual task inside a job.

Example:
- Run a command
- Checkout repository
- Build an application
- Run tests

## 6. Trigger
A trigger determines when a workflow runs.

Examples:
- push: Runs when code is pushed.
- pull_request: Runs when a pull request event happens.
- workflow_dispatch: Allows manual execution.

## 7. GitHub Pages
GitHub Pages is a hosting service for static websites.
It can publish a website directly from a GitHub repository.

## Key Takeaway
GitHub Actions automates tasks using workflows, jobs and steps.
GitHub Pages can be used to publish project documentation.
