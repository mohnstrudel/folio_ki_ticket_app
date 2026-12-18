# Folio

Folio is the Rails foundation for the HandsomeCake Goodies and Spacy Noodles helpdesk.

## Local setup

Use the Ruby version in `.ruby-version`, Bundler and a running PostgreSQL server. The default local connection uses the current operating system user and a Unix socket. The role needs permission to create `folio_development` and `folio_test`, or access to those databases if already provisioned.

Run `bin/setup` to install dependencies, prepare the databases and start Rails. Check [the health endpoint](http://localhost:3000/up) for HTTP 200.

To prepare the app and run tests without starting a server, use

```sh
bin/setup --skip-server
bundle exec rspec spec/requests/health_spec.rb
bundle exec rspec
```

See [Architecture](ARCHITECTURE.md) for application boundaries and the [implementation plan](IMPLEMENTATION_PLAN.md) for current progress.

## Local preview

After setup, run `bin/rails preview:staff` in a development terminal. Choose a password at the hidden prompt, then sign in as `mara@example.test` at [Folio](http://127.0.0.1:3000). This opt-in task creates an administrator for both sample brands and stops if that email already exists. The fictional conversations, orders, budgets and activity are read from `preview/brands.yml` in development and tests only.

## Business calendar

Set `FOLIO_TIME_ZONE` to an IANA time zone before starting Rails. The default is `Europe/Berlin`. Rails stores timestamps in UTC and starts weeks on Monday. Use `business_time(timestamp)` in views for local timestamps and `number_to_currency(amount)` for amounts in EUR.
