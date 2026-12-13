# CI/CD 2 - Gate Test & Branch Protection

## 1. What is Automated Testing?
Automated testing allows GitHub Actions to run tests automatically
when code changes are submitted.

It helps identify errors before code is merged.

## 2. What is a Test Gate?
A test gate is a condition that must pass before code can proceed
to the next stage.

Example:
- Developer creates a pull request.
- GitHub Actions runs automated tests.
- If tests pass, the pull request can be merged.
- If tests fail, the issue must be fixed.

## 3. What is Branch Protection?
Branch protection is a GitHub feature that protects important
branches such as main.

It can enforce rules before changes are merged.

Examples:
- Require pull requests.
- Require status checks to pass.
- Require approvals before merging.

## 4. Why is it Important?
- Prevents broken code from entering main.
- Improves code quality.
- Ensures tests are completed before merging.
- Protects the main branch.

## Key Takeaway
Automated tests check code quality.
Branch protection ensures that required checks are completed
before changes are merged into the main branch.
