# Test Structure

This directory is reserved for unit tests, widget tests, and integration tests.

## Directory Structure

```
test/
├── unit/           # Unit tests for business logic (cubits, repositories, services)
├── widget/         # Widget tests for individual UI components
├── integration/    # Integration tests for full user flows
└── fixtures/       # Test data and mocks
```

## Getting Started

To run tests:

```bash
flutter test
```

To run tests with coverage:

```bash
flutter test --coverage
```

## Test Naming Convention

- Unit tests: `{feature}_cubit_test.dart`, `{feature}_repo_test.dart`
- Widget tests: `{widget}_test.dart`
- Integration tests: `{flow}_test.dart`

## Test Organization

Each test file should:
1. Group tests by feature/functionality
2. Use descriptive test names
3. Follow AAA pattern (Arrange, Act, Assert)
4. Use mocks for external dependencies
