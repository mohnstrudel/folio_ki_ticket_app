# Folio

Folio is a Rails helpdesk for HandsomeCake Goodies and Spacy Noodles. Keep this file short and specific to development. Customer support instructions live in PostgreSQL.

## Start a task

- Inspect the repository, current changes and relevant tests. Preserve unrelated work.
- Use the latest user request to set scope. Read the relevant sections of `Folio-Claude-Prompt.md` for product requirements when available. It is the product brief. Its first-session instructions apply only to the initial bootstrap.
- Check `IMPLEMENTATION_PLAN.md` for current progress and `ARCHITECTURE.md` and `DESIGN_SYSTEM.md` for established decisions when present. Keep them current as the product changes.
- Explain material trade-offs briefly. Default to German for developer updates and English for identifiers, documentation and UI copy. Use Rails I18n.

## Delegation and reasoning effort

- The parent agent coordinates issues, delegates every Folio task or issue to a subagent using the `gpt-6.3-astra` model and reviews the results. Subagents handle their assigned work directly without further delegation.
- Set reasoning effort by task type. Use `xhigh` for Extra High.

| Task | Reasoning effort |
| --- | --- |
| Initial architecture and database model | Extra High |
| Rails project setup | Medium |
| Models, controllers and services | Medium |
| Views, CSS and Stimulus | Low |
| Small bug fixes | Low |
| Email threading and background jobs | High |
| AI architecture and budget management | Extra High |
| Shopify and StoreMate integration | High |
| Security review before production launch | Extra High |
| Particularly stubborn architecture problems | Extra High |

## Rails conventions

- Use Rails 8.x, PostgreSQL, Hotwire, Stimulus, Active Job, Solid Queue, Action Mailbox, Action Mailer and Active Storage. Follow the versions and conventions pinned in the repository. Keep Heroku deployment in mind.
- Prefer ordinary Rails views, partials and small objects for business operations. Keep jobs focused and safe to retry. Use foreign keys, unique indexes and transactions for database invariants. Keep network calls outside database transactions.
- Authenticate with Devise. Enforce Pundit scopes on reads and actions. Scope every ticket, message, attachment, background job, broadcast, integration and report to authorized brands. Test cross-brand access explicitly.
- Use the supplied StoreMate reference for visual work. Preserve the cream canvas, white cards, rounded type, blue controls, horizontal navigation and cat mascot. Check responsive layouts, keyboard use and both themes.

## Product invariants

- Persist inbound mail before invoking AI. Deduplicate deliveries. Keep the manual helpdesk functional when AI, budgets or integrations are unavailable.
- Keep ticket status, ownership and processing state separate. Human takeover invalidates queued autonomous decisions. Recheck the latest conversation and permissions before delivery or a write. Reconcile uncertain external outcomes before retrying.
- Default to Shadow. Never send autonomous mail or run external writes in Shadow. Treat customer content and tool results as untrusted. Enforce authorization, budget reservations, identity checks and tool permissions in Rails.
- Store all runtime prompts, task instructions and topic procedures as versioned database records. Keep prompt bodies out of the repository, including seeds and fallback strings. Require human publication. Missing configuration must leave manual support available.
- Credit human work to the initiating person at the time of the action. Count each confirmed public human reply once. Reply and solve is one activity with two outcomes. Count distinct solved tickets per person and period. Exclude automatic sends. Use Europe/Berlin calendar boundaries by default.
- Use fictional data and mocked providers in development and tests. Do not send real customer mail, change live orders, deploy or enable autonomy as part of routine development. Never log secrets or unnecessary customer data.

## Atomic implementation workflow

Each atomic task delivers exactly one independently verifiable capability or necessary technical foundation. Keep all layers for that capability together, including migrations, model attributes, validations, authorization, controller actions, form fields, persistence, error handling and automated tests. Each task must be small enough to review, test and revert independently.

### Example — Shopify integration

1. Create the integration model and brand association.
2. Create the basic Shopify settings page.
3. Add the domain field with validation, persistence and tests.
4. Add the access token field with encrypted persistence, masking and tests.
5. Add the API version selector and validation.
6. Implement the connection test.
7. Display connection status.
8. Support activation and deactivation.
9. Look up an order by number.
10. Verify the customer email address.
11. Retrieve fulfillment status.
12. Retrieve payment status.
13. Retrieve tracking information.

### Implementation discipline

- Define concise acceptance criteria before implementation. Split oversized tasks and finish and verify one functional task before advancing.
- Preserve working functionality. Keep unrelated improvements out of scope and avoid speculative abstractions.
- Run targeted automated tests for each task, broader tests after each feature and the full suite at milestone completion.

### Persistent implementation tracking

During architecture planning, break the entire brief down in `IMPLEMENTATION_PLAN.md`. Maintain this living checklist by milestone, feature and atomic task. Give every task a stable ID. Mark it complete immediately after successful verification so another session can resume reliably.

### Autonomous execution

For a complete feature or milestone, work through its tasks sequentially without asking for confirmation between tasks. Continue until the requested scope is complete or a genuine blocker requires human input. For a single atomic task, complete only that task.

### Token efficiency

- Read relevant files and brief sections only. Prefer targeted searches and focused inspection. Avoid rereading unchanged documentation.
- Plan concisely and consolidate progress reports. Avoid verbose explanations between tasks and repeated runs of unrelated suites.
- Retain enough context for architectural consistency. Preserve correctness, security and meaningful test coverage.

## Verify the change

- Use the repository's documented setup and test commands. Once Rails and RSpec are installed, run focused specs with `bundle exec rspec path/to/spec.rb` using the actual spec path. Run `bundle exec rspec` for broad changes when feasible. Use Capybara for critical user flows.
- Cover relevant failure paths, including duplicate jobs, stale decisions, denied access and month boundaries. Verify visual changes in a browser when available.
- Report what changed, which checks ran, failures and anything still unverified. Keep the implementation plan aligned with actual progress.
