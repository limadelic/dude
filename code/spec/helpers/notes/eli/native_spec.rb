require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/helpers/notes/eli/native'

describe Dude::Helpers::Notes::Eli::Native do
  include RR::DSL

  let(:linter) { Object.new }

  before { stub(linter).run(['pr']) { 1 } }

  describe '#call' do
    it 'gives the code of the elint run of the word' do
      expect(described_class.new('pr', linter).call).to eq 1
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
