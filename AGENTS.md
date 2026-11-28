# bearings

A themeless docs engine: plain markdown guides in, a checked static site and llms.txt out.

## Commands

Everything runs through its `bin/` script, never a tool directly (`rake`, `rubocop`, `steep`, `vitest`, `oxlint`, `tsc`, `vite`, `playwright`).

| Script                        | What it does                                                                    |
| ----------------------------- | ------------------------------------------------------------------------------- |
| `bin/setup`                   | Install dependencies on a fresh checkout                                        |
| `bin/test [paths]`            | Run the tests; pass files to run only those                                     |
| `bin/lint [--fix] [paths]`    | Check lint and formatting; `--fix` fixes what it can                            |
| `bin/typecheck`               | Type-check the code                                                             |
| `bin/generate [--watch]`      | Regenerate the generated files; `--watch` keeps them current                    |
| `bin/build`                   | Build what the repo ships                                                       |
| `bin/docs [--serve\|--check]` | Build the docs; `--serve` serves them, `--check` checks them                    |
| `bin/check`                   | `bin/lint --fix`, `bin/typecheck`, `bin/test`: run before calling a change done |
| `bin/ci`                      | Run exactly what CI runs, without fixes: run before pushing                     |

## Layout

- `lib/bearings.rb` is the entry point: it sets up Zeitwerk, which loads everything under `lib/bearings/`, so a file's path must match its constant's name (`lib/bearings/report.rb` is `Bearings::Report`). Never `require` a file in `lib/`.
- Namespaces are compact (`module Bearings::Report`), except `lib/bearings/version.rb`, which the gemspec loads before anything else and the entry point `require_relative`s, and `module Bearings` itself where it holds a record owned by `Bearings` (the Records rule puts a record in its owner's body).
- `test/` mirrors `lib/`: `test/bearings/report_test.rb` tests `lib/bearings/report.rb`. Fixtures go in `test/fixtures/<topic>/`.
- `sig/generated/` holds the signatures `bin/generate` writes from `lib/`'s inline annotations, `sig/manual/` the hand-written ones, mirroring `lib/`, and `sig/_private/` stubs for gaps in other gems' signatures.
- `docs/` holds bearings' own guides and `docs-site/` builds them with bearings: its manifest, and an example layout, landing page and stylesheet the gem never ships.
- The gemspec ships `lib/`, `sig/`, `README.md`, `CHANGELOG.md` and `LICENSE`. `bin/build` fails when the gem leaves out a file in `lib/` or `sig/`, then installs the built gem into an empty `GEM_HOME` and loads every file.

## Releasing

- release-please keeps a release PR open that bumps `VERSION` in `lib/bearings/version.rb` and `Gemfile.lock`, and writes the `CHANGELOG.md` section, from the PR titles merged since the last release. Never edit the version or `CHANGELOG.md` by hand.
- Merging the release PR tags the release, and `.github/workflows/release.yml` builds the gem in an unprivileged job, then publishes that file to RubyGems with trusted publishing from the `release` environment. It then calls `.github/workflows/docs.yml`, which deploys `_site/` to the `gh-pages` branch; run that workflow by hand to redeploy between releases.

## Code style

- Prefer functional style: enumerable / array methods (`map`, `filter`, `reduce`) over manual loops.
- Favor immutability — return new values rather than mutating arguments.
- Write pure functions where possible; isolate side effects (I/O, DB, network) behind clear boundaries.
- Use a class only when an instance has identity, lifecycle, or mutable state. Otherwise use a module of pure functions. A class whose methods are all static (`self.foo`) is a module wearing pants.
- Default to composition — pass collaborators ("has-a") rather than inheriting from a parent ("is-a"). For shared _shape_, use an interface, structural type, or duck typing. Reserve inheritance for genuine "is-a" with shared _implementation_, or framework-mandated parents (`ApplicationRecord`, `Sidekiq::Worker`, custom `Error` subclasses).
- Don't use thrown exceptions for control flow — return an explicit result type, or follow the pattern this repo already uses. Reserve `throw` / `raise` for truly exceptional circumstances: programmer errors, unrecoverable state, framework-level boundaries.

### Dependency injection

Don't construct or reach for collaborators inside a function or class — accept them as constructor or function parameters, typed as the **smallest interface** that captures what the function actually uses (`Emailer` with a `send` method, not `SendgridEmailService` with its 40-method API). Wire concrete implementations at the **application edge** — `main`, the entry point, a composition root.

**Smell:** a function or class taking 8+ dependencies is doing too much — split it.

**Exempt:** framework globals that ship first-class test seams — Rails `ActiveRecord` (`User.find`, `user.save`), `ActionMailer` (`UserMailer.welcome(user).deliver_later`), `ActiveJob`. The test database, `ActionMailer::TestHelper`, and `perform_enqueued_jobs` already provide the seam DI exists to create, so calling them in place costs none of the testability or swappability the rule protects. The rule still binds collaborators that lack such a seam: third-party clients (`Stripe::Client`, an HTTP or S3 SDK) and this repo's own service objects — inject those.

## Testing

- Every module of behaviour gets a test file, even if it's only a smoke test. A unit with no behaviour — pure constants, data definitions, types — needs no test file.
- Only test what can change. Static code — generated files, constants, trivial accessors — gets at most a smoke test. Generated code is pinned at its generator: test the generator, not each generated output.
- A test file tests only the concerns of the unit it's mapped to. If testing X requires driving Y's entry point, either the behaviour belongs in X's own file with collaborators injected, or Y's file is covering for a missing X test. A behaviour belongs to the unit whose contract it is, even when observing it means calling through an object that unit returns. A composer's tests assert the composer's outcomes only — never a collaborator's branches, which are pinned in the collaborator's own file.
- Order tests the way the code is ordered: they follow the source's structure, and within a routine they follow execution order (validation behaviour first).
- Test all branches in reason: every early return, conditional, and error path gets a test — unless the branch is dead or a programmer-error tripwire.
- One assertion per test: each `it` makes exactly one `assert_*` or `expect`. A test that wants two is two tests.
- Never mock code you own. Don't patch a module, method or import to change what it does (`vi.mock`, `vi.spyOn`, `Minitest::Mock`, `stub`); pass the unit a fake through the parameters it already takes its collaborators by.

## Ruby typing

- Steep runs `D::Ruby.all_error`: every diagnostic is an error. Fix the annotation or the code; never disable a diagnostic in the Steepfile. The only escape is a targeted inline suppression with a comment saying why.
- Annotate every method in `lib/` with rbs-inline doc style: one `# @rbs name: Type` per param plus `# @rbs return: Type`, never the one-line method-type or `#:` method form. The exceptions take the whole-method form: a generic method (`# @rbs [T] (T value) -> Array[T]`), which the per-parameter tags can't express, and a method with a parameter whose name starts with `_` (`# @rbs (String _prompt) -> void`), since rbs-inline ignores a `# @rbs _prompt:` tag and leaves the parameter untyped. Constants and `attr_reader`s rbs-inline can't infer take a trailing `#: Type` on the same line; one on the line above is ignored.
- An `attr_reader`/`attr_writer` needs a `# @dynamic name` line directly above it, or Steep reports `MethodDefinitionMissing`.
- Declare an interface only when different objects satisfy it — two or more implementers, or a contract a consumer implements — or when a boundary forbids naming the one class. When only one class is ever passed, annotate that class; a test fake is not a second implementer.
- A record with fields and no behaviour is a `Data.define` when its fields don't change after it's built. Assign it to a bare constant inside its owner's body (`module Shop::Orders; Line = Data.define(...)`), each member with a trailing `#: Type` on its line: rbs-inline emits no signature for the compact `Owner::Name = Data.define(...)` form. Once it needs a method, a default or a field that changes, it's a class with typed accessors and a typed `initialize`, frozen when nothing changes: Steep can't see methods defined in a `Data.define` block, and `Data` has no keyword defaults. Mutation is fine where it fits, just never in a `Struct`: rbs-inline marks every `Struct.new` argument optional while typing each member as non-nil, so Steep accepts `Point.new(1).y + 1`, which raises at runtime.
- `sig/generated/` is written by `bin/generate` from the inline annotations: never hand-edit it, and commit it with the `lib/` change that moved it.
- `sig/manual/` mirrors `lib/` for hand-written signatures rbs-inline can't generate: interfaces, and the `extend self` re-declaration every `extend self` module needs (rbs-inline drops `extend self`). A type alias may instead be declared inline with `# @rbs!` beside the code that uses it.
- `sig/_private/` holds stubs for gaps in stdlib and third-party signatures, one file per gem or library (`open3.rbs`). Check the gem's own RBS and gem_rbs_collection before writing one, and delete the stub once real signatures exist. RBS skips `_`-prefixed directories in library mode, so the stubs never reach projects that install this one.

## Comments and documentation

**The default is no comment.** Names, types, and structure carry the meaning; when they don't, fix them rather than explain them. Delete the comment and read the code cold: if the intent is still recoverable, it stays deleted. Keep only a _why_ the code can't show — a non-local constraint, an external quirk, a deliberate tradeoff, a safety invariant — and put it at the line it explains, not in a header.

Never: a restatement of the code (appending "so that…" doesn't rescue it), types the type system already states, or history ("was X, now Y").

Documentation lives in the guides, not in comments. What a signature can't express — what a method raises, ordering guarantees, what an implementer must honour — is documented there.
