# Andre Castro Personal Site

Static personal profile site published with GitHub Pages at https://almont.github.io/.

## Validate

Run the local validation script before committing changes:

```bash
ruby scripts/validate_site.rb
```

The script checks the page structure, security policy, optimized assets, manifest setup, and approved profile copy.

## Preview

Serve the site locally from the repository root:

```bash
ruby -run -e httpd . -p 8000
```

Then open http://localhost:8000.
