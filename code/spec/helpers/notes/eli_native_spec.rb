require_relative '../../spec_helper'
require 'eli'
require_relative '../../../lib/dude/helpers/notes/eli_native'

describe Dude::Helpers::Notes::EliNative do
  include RR::DSL

  let(:cli) { Object.new }

  describe '#call' do
    it 'gives the code of the elint run of the word' do
      stub(::Eli::CLI).new(['pr']) { cli }
      stub(cli).run { 1 }
      expect(described_class.new('pr').call).to eq 1
    end

    it 'prints the pr fault when the repo is on a branch other than wip' do
      git = ENV.keys.grep(/\AGIT_/)
      saved = ENV.to_h.slice(*git)
      git.each { |key| ENV.delete(key) }
      Dir.mktmpdir do |dir|
        Dir.chdir(dir) do
          system('git', 'init', '-q', '-b', 'main')
          system('git', 'config', 'user.name', 'dude')
          system('git', 'config', 'user.email', 'dude@example.com')
          system('git', 'commit', '-q', '--allow-empty', '-m', 'start')
          system('git', 'checkout', '-q', '-b', 'scratch')
          expect { expect(described_class.new('pr').call).to eq 1 }
            .to output(/pr\/branch is scratch, use wip/).to_stdout
        end
      end
    ensure
      ENV.update(saved)
    end
  end
end
