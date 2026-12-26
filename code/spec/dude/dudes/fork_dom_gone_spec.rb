require_relative '../../spec_helper'
require 'json'
require 'tmpdir'
require_relative '../../../lib/dude/transcript/dude_registry'

describe Dude::Transcript::DudeRegistry do
  def registry_of(dir)
    path = File.join(dir, 'roster.json')
    silos = {
      'oak' => { 'id' => 'o1', 'type' => 'core', 'dom' => 'plum' },
      'oak ⑂ fig' => { 'id' => 'f1', 'parent' => 'oak', 'fork' => 'fig' }
    }
    doms = { 'plum' => { 'path' => '/fixture/plum', 'removed' => true } }
    File.write(path, JSON.generate('silos' => silos, 'doms' => doms))
    described_class.new(path).tap(&:load)
  end

  it 'hides a fork with no dom when the dom of its parent is gone' do
    Dir.mktmpdir('forkgone') do |dir|
      registry = registry_of(dir)
      expect(registry.roster.keys).not_to include('oak', 'oak ⑂ fig')
    end
  end
end
