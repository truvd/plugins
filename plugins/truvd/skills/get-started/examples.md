# Local examples

Adapt the route and expected data to a known fixture. Keep only steps that apply.

```yaml
name: Product details
steps:
  - name: The API returns the selected product
    api: GET ${API_URL}/products/42
    expect: { status: 200, body.name: Tea }
  - name: A shopper sees the product name
    browser:
      - open: ${APP_URL}/products/42
      - see: Tea
```

Use `truvd result get` for the latest result and `truvd open` for the local viewer.
