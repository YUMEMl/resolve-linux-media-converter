# Security

The converter runs FFmpeg locally and does not make network requests. Source
media is opened read-only. Output is written to a separate temporary file and
validated before it is moved into place.

To report a vulnerability, use GitHub's private vulnerability reporting if it
is enabled for the repository. Otherwise, open an issue without including
private video files, personal paths, credentials, or complete logs. A short
reproduction using generated media is preferred.

Converted files and logs are not removed during uninstall.
