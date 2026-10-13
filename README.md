# Expense Manager — CI/CD Design

## 1. Project Overview

The project consists of a Laravel REST API backend and a Flutter mobile application.

GitHub is used for source code management and collaboration. GitHub Actions is the planned CI/CD automation platform.

## 2. Branching Strategy

- `main`: stable and release-ready code.
- `develop`: integration branch for completed features.
- `feature/*`: branches for individual features or tasks.

Changes are proposed through Pull Requests. Direct pushes to `main are avoided.

## 3. Continuous Integration (CI)

### Backend — Laravel

1. Checkout source code.
2. Set up the required PHP version.
3. Install Composer dependencies.
4. Run static checks or coding standards checks.
5. Configure the test environment and database.
6. Execute automated tests using PHPUnit or Pest.
7. Report the result to the Pull Request.

### Frontend — Flutter

1. Checkout source code.
2. Set up the Flutter SDK.
3. Resolve dependencies using `flutter pub get`.
4. Run `flutter analyze`.
5. Run `flutter test`.
6. Build the Android APK/AAB when required.
7. Report the result to the Pull Request.

## 4. Continuous Delivery / Deployment (CD)

### Backend

After CI passes and changes are approved, deploy the Laravel API to a staging environment. Verify the health endpoint and essential API functions before promoting the release to production.

### Frontend

Build the Flutter application and distribute the APK/AAB to testers or the selected release channel.

## 5. Security

- Store deployment credentials and API secrets in GitHub Actions Secrets or the hosting provider's secret manager.
- Do not commit `.env` files or production credentials.
- Use a separate test database.
- Restrict production deployment permissions.

## 6. Current Status

The repository and CI/CD process are in the design stage. Automated tests and deployment workflows will be completed after the Laravel and Flutter source code and target deployment environments are available.
