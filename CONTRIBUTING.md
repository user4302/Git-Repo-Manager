# Contributing to Git Repository Manager

Thank you for your interest in contributing to Git Repository Manager! This document provides guidelines and information for contributors.

## Getting Started

### Prerequisites

- Windows 10/11 with PowerShell 7.2 or higher
- Git for Windows (latest version)
- Basic understanding of PowerShell scripting
- Familiarity with Git operations and workflows

### Development Setup

1. **Fork and clone the repository**:
   ```bash
   git clone https://gitlab.com/user4302_Projects/coding/powershell/git-repo-manager.git
   cd git-repo-manager
   ```

2. **Create a feature branch**:
   ```bash
   git checkout -b feature/your-feature-name
   ```

3. **Test your setup**:
   ```powershell
   .\GitRepoManager.ps1
   ```

## Contribution Guidelines

### Code Style Standards

- **PowerShell Best Practices**: Follow Microsoft PowerShell coding guidelines
- **Function Naming**: Use approved PowerShell verbs (Get, Set, New, Remove, etc.)
- **Variable Naming**: Use PascalCase for variables, camelCase for parameters
- **Comments**: Add meaningful comments for complex logic
- **Error Handling**: Implement proper try-catch blocks with meaningful error messages

### Module Structure

- Keep functions modular and focused on single responsibilities
- Use the existing module structure:
  - `FunctionsRepo.psm1`: Repository management operations
  - `FunctionsGit.psm1`: Git operations and workflows
  - `FunctionsUtil.psm1`: Utility functions and configuration
  - `FunctionsSpecific.psm1`: Specialized repository handling

### Testing Requirements

- **Manual Testing**: Test all new functionality with various repository types
- **Edge Cases**: Consider empty repositories, network issues, permission problems
- **Backward Compatibility**: Ensure changes don't break existing functionality
- **Logging**: Verify all operations are properly logged

### Documentation Updates

- **README.md**: Update for new features or configuration options
- **CHANGELOG.md**: Add entries for all significant changes
- **Code Comments**: Update inline documentation for new functions
- **Configuration Examples**: Update example files if adding new options

## Types of Contributions

### Bug Reports

When reporting bugs, please include:

- **Environment**: Windows version, PowerShell version, Git version
- **Steps to Reproduce**: Detailed steps to reproduce the issue
- **Expected Behavior**: What should happen
- **Actual Behavior**: What actually happens
- **Error Messages**: Complete error messages and stack traces
- **Log Files**: Relevant log entries from the application

### Feature Requests

For feature requests, please provide:

- **Use Case**: Describe the problem you're trying to solve
- **Proposed Solution**: How you envision the feature working
- **Alternatives Considered**: Other approaches you've thought about
- **Impact**: Who would benefit from this feature

### Code Contributions

#### Before Submitting

1. **Test thoroughly** with multiple repository types and scenarios
2. **Follow coding standards** outlined above
3. **Update documentation** for any new features
4. **Check for existing issues** to avoid duplicates
5. **Ensure backward compatibility** with existing configurations

#### Submission Process

1. **Create a feature branch** from the main branch
2. **Implement your changes** with proper testing
3. **Update documentation** as needed
4. **Commit changes** with clear, descriptive messages
5. **Push to your fork** and create a merge request

#### Commit Message Format

Use conventional commit format:

```
type(scope): description

[optional body]

[optional footer]
```

Examples:
- `feat(git): add support for shallow clone operations`
- `fix(repo): resolve issue with duplicate repository names`
- `docs(readme): update installation instructions for PowerShell 7.2+`

## Development Workflow

### 1. Setup Development Environment

```powershell
# Verify PowerShell version
$PSVersionTable.PSVersion

# Test module imports
Import-Module .\Functions\FunctionsRepo.psm1
Import-Module .\Functions\FunctionsGit.psm1
Import-Module .\Functions\FunctionsUtil.psm1
Import-Module .\Functions\FunctionsSpecific.psm1
```

### 2. Make Changes

- Edit the appropriate module files
- Test changes with various repository types
- Verify logging functionality
- Update documentation

### 3. Testing Checklist

- [ ] Application starts without errors
- [ ] All menu options work correctly
- [ ] Repository operations (add/remove/show/open) function properly
- [ ] Git operations (status/sync) work with various repository states
- [ ] Specialized workflows (Syncthing, WiFi, computer branches) function
- [ ] Configuration files are created and read correctly
- [ ] Logging captures all operations with proper timestamps
- [ ] Error handling works for edge cases

### 4. Submit Changes

```bash
# Add and commit changes
git add .
git commit -m "feat(scope): add your feature description"

# Push to fork
git push origin feature/your-feature-name

# Create merge request on GitLab
```

## Code Review Process

### What Reviewers Look For

- **Functionality**: Does the code work as intended?
- **Code Quality**: Is the code clean, readable, and maintainable?
- **Testing**: Has the code been thoroughly tested?
- **Documentation**: Is the documentation updated and accurate?
- **Performance**: Are there any performance implications?
- **Security**: Are there any security considerations?

### Review Response

- Address reviewer comments promptly
- Provide clear explanations for design decisions
- Update code and documentation as requested
- Maintain professional and constructive communication

## Community Guidelines

### Communication

- **Be Respectful**: Treat all community members with respect
- **Be Constructive**: Provide helpful, constructive feedback
- **Be Inclusive**: Welcome contributors of all experience levels
- **Be Patient**: Remember that everyone is volunteering their time

### Support Channels

**For any questions, bug reports, feature requests, or security concerns, please open an issue on GitLab: https://gitlab.com/user4302_Projects/coding/powershell/git-repo-manager/-/issues**

No email or direct messaging support is available.

## Recognition

Contributors will be recognized in:

- **README.md**: Acknowledgments section
- **CHANGELOG.md**: Credit for specific contributions
- **Git History**: Proper attribution in commit messages

## License

By contributing to this project, you agree that your contributions will be licensed under the same MIT License as the project.

---

Thank you for contributing to Git Repository Manager! Your contributions help make this tool better for everyone.
