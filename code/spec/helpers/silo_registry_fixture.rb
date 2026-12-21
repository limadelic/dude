require_relative '../../lib/dude/transcript/silo_registry'

Dude::Transcript::SiloRegistry.path = File.expand_path(
  '../fixtures/silos.json', __dir__
)
