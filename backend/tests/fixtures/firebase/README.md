# Firebase test keys

Throwaway RSA keys used only by the test-suite to mint Firebase-style ID
tokens. They are not used anywhere else, are never shipped (`tests/` is
excluded from the API image by `.dockerignore`) and grant no access to any
Firebase project.

- `test-signing-key.pem`: signs test tokens. Its public half is
  `jwks.json` (key id `resonance-test-key-1`), which the tests serve in place
  of Google's `securetoken@system.gserviceaccount.com` JWKS.
- `untrusted-signing-key.pem`: signs tokens that must be rejected (the key
  is not in `jwks.json`).
