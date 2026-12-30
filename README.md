# particle

Use this package when a picture holds many particles: a galaxy of a hundred thousand stars, dust that gathers into a word and settles on a mesh, sparks streaking past, confetti thrown into the air.

Class: composition.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €2,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/particle", branch: "main")`
- `.product(name: "Particle", package: "particle")`

Module `Async` here has the same name as the one of vapor/core; to use both, write:

`.product(name: "Async", package: "core", moduleAliases: ["Async": "VaporAsync"])`

Module `Either` here has the same name as the one of pointfreeco/swift-prelude; to use both, write:

`.product(name: "Either", package: "swift-prelude", moduleAliases: ["Either": "PointFreeEither"])`

Module `Path` here has the same name as the one of mxcl/path.swift; to use both, write:

`.product(name: "Path", package: "path.swift", moduleAliases: ["Path": "MXPath"])`

Module `Path` here has the same name as the one of mxcl/swift-sh, and no alias is known to build both into one app.

Module `Storage` here has the same name as the one of supabase/supabase-swift; to use both, write:

`.product(name: "Storage", package: "supabase-swift", moduleAliases: ["Storage": "SupabaseStorage"])`

Module `Tagged` here has the same name as the one of pointfreeco/swift-tagged; to use both, write:

`.product(name: "Tagged", package: "swift-tagged", moduleAliases: ["Tagged": "PointFreeTagged"])`

## Products

- `Particle` (library)

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### Particle

- `Particle` (enum)
- `Particle.Box` (struct)
- `Particle.Card` (struct)
- `Particle.Card.Cut` (enum)
- `Particle.Cards` (struct)
- `Particle.Clearance` (struct)
- `Particle.Clock` (struct)
- `Particle.Confetti` (struct)
- `Particle.Confetti.Piece` (struct)
- `Particle.Disc` (struct)
- `Particle.Dot` (struct)
- `Particle.Dot.Shutter` (enum)
- `Particle.Draws` (struct)
- `Particle.Drift` (struct)
- `Particle.Drift.Failure` (typealias)
- `Particle.Drift.Grain` (typealias)
- `Particle.Drift.Setting` (typealias)
- `Particle.Drift.Spread` (struct)
- `Particle.Drift.Sway` (struct)
- `Particle.Drift.Twinkle` (struct)
- `Particle.Flight` (struct)
- `Particle.Flutter` (struct)
- `Particle.Form` (protocol)
- `Particle.Formation` (struct)
- `Particle.Formation.Cast` (struct)
- `Particle.Formation.Pose` (struct)
- `Particle.Formation.Step` (struct)
- `Particle.Formation.Walk` (struct)
- `Particle.Glint` (struct)
- `Particle.Glint.Moment` (struct)
- `Particle.Glint.Style` (struct)
- `Particle.Grain` (struct)
- `Particle.Grain.Style` (struct)
- `Particle.Grain.Style.Brightness` (struct)
- `Particle.Grain.Style.Large` (struct)
- `Particle.Grain.Style.Small` (struct)
- `Particle.Home` (struct)
- `Particle.Light` (struct)
- `Particle.Light.Error` (enum)
- `Particle.Mote` (struct)
- `Particle.Orbit` (struct)
- `Particle.Passage` (struct)
- `Particle.Points` (struct)
- `Particle.Population` (struct)
- `Particle.Pose` (struct)
- `Particle.Shape` (protocol)
- `Particle.Sheen` (struct)
- `Particle.Shockwave` (struct)
- `Particle.Shockwave.Moment` (struct)
- `Particle.Shockwave.Ring` (struct)
- `Particle.Shockwave.Style` (struct)
- `Particle.Shockwave.Style.Trail` (struct)
- `Particle.Shutter` (struct)
- `Particle.Spiral` (struct)
- `Particle.Spiral.Polar` (struct)
- `Particle.Surface` (struct)
- `Particle.Trace` (struct)
- `Particle.Trace.Piece` (struct)
- `Particle.Twinkle` (struct)
- `Particle.Twinkle.Moment` (struct)
- `Particle.Twinkle.Ray` (struct)
- `Particle.Twinkle.Style` (struct)
- `Particle.View` (struct)
- `Particle.View.Sight` (struct)
