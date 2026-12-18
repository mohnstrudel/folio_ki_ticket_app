# Folio architecture

Folio is a Rails monolith backed by PostgreSQL. Ruby and Rails versions are pinned in `.ruby-version` and `Gemfile.lock`. Rails renders HTML with ERB, Turbo handles navigation and partial updates, and Stimulus handles local interactions. The web process exposes `GET /up` for liveness. Database preparation and the PostgreSQL-backed RSpec suite verify database connectivity separately.

## Application boundaries

The [implementation plan](IMPLEMENTATION_PLAN.md) tracks delivery of these design decisions.

- Devise authenticates staff. Each brand membership grants the agent or administrator role for that brand, with agent as the default. Pundit scopes brand reads to active members and staff lists to that brand's administrators. Resolve one authorized brand for every write.
- The session stores an optional brand ID. Use `visible_brands` for browsing and reporting, scoped to current memberships. A revoked selection returns no records until the user chooses another scope. Writes require an explicit brand through an authorized route or record even in All brands.
- Administrators may grant access to existing accounts visible through brands they administer. Account activation affects every brand and requires administration rights for all of them. Staff retain their final membership for reactivation. Administrators cannot remove their own access or change their own role. Staff changes lock the actor and target accounts in ID order and recheck permissions before writing.
- Persist inbound mail and the processing handoff together before starting AI work. Use Active Job with Solid Queue for retryable background operations. Keep provider calls outside database transactions.
- Keep prompts and their publication history in PostgreSQL. Rails enforces permissions, identity, spending limits and delivery decisions. Human support must work with AI disabled.
