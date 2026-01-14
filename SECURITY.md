# Security Policy

## Supported Versions

| Version | Supported          |
|---------|--------------------|
| 1.0.x   | ✅                |

## Reporting a Vulnerability

**For any security concerns or vulnerability reports, please open an issue on GitLab: https://gitlab.com/user4302_Projects/coding/powershell/git-repo-manager/-/issues**

No email or direct messaging support is available.

### Reporting Guidelines

- **Provide detailed information** about the vulnerability
- **Include steps to reproduce** the security issue
- **Describe the potential impact** of the vulnerability
- **Specify the version** of Git Repository Manager affected
- **Include environment details** (Windows version, PowerShell version, etc.)

### Response Timeline

- **Initial response**: Within 48 hours of issue creation
- **Assessment**: Within 7 days for initial evaluation
- **Resolution**: As soon as possible based on severity

### Security Best Practices

This application follows these security practices:

- **No hardcoded credentials** or sensitive information
- **User data storage** in local user documents folder only
- **Git operations** use existing authenticated Git configurations
- **PowerShell execution** respects system execution policies
- **File operations** limited to user-specified directories

### Potential Security Considerations

Users should be aware of:

- **Git credentials** are managed through Git's own credential system
- **Configuration files** stored in user documents with standard file permissions
- **Log files** may contain repository paths and Git operation outputs
- **Network operations** depend on Git's own security mechanisms
- **PowerShell scripts** run with user's current permissions

### Recommendations

- Keep PowerShell and Git updated to latest versions
- Use appropriate file permissions for configuration files
- Review log files periodically for sensitive information
- Use secure Git credential management practices
- Follow Windows security best practices

---

Thank you for helping keep Git Repository Manager secure!
