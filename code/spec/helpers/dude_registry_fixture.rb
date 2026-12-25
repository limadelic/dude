require_relative '../../lib/dude/transcript/dude_registry'

Dude::Transcript::DudeRegistry.path = File.expand_path(
  '../fixtures/silos.json', __dir__
)
