require_relative '../../spec_helper'
require 'json'
require 'tmpdir'
require_relative '../../../lib/dude/helpers/power/retire_command'
require_relative '../../../lib/dude/transcript/dude_registry'

describe Dude::Helpers::Power::RetireCommand do
  def registry_of(dir)
    path = File.join(dir, 'roster.json')
    silos = {
      'oak' => { 'id' => 'o1', 'type' => 'core', 'dom' => 'plum' },
      'oak ⑂ fig' => { 'id' => 'f1', 'parent' => 'oak', 'fork' => 'fig' }
    }
    doms = { 'plum' => { 'path' => '/fixture/plum' } }
    File.write(path, JSON.generate('silos' => silos, 'doms' => doms))
    Dude::Transcript::DudeRegistry.new(path).tap(&:load)
  end

  it 'starts a fork with no dom in the dom of its parent' do
    Dir.mktmpdir('forkstart') do |dir|
      registry = registry_of(dir)
      targets = [['oak ⑂ fig', 'f1', registry.roster['oak ⑂ fig']]]
      command = described_class.new([], registry)
      launched = command.send(:launch_targets, targets, registry)
      expect(launched).to eq([['oak ⑂ fig', 'f1', '/fixture/plum']])
    end
  end
end
