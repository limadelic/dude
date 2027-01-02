require_relative '../../../../spec_helper'
require_relative '../../../../../lib/dude/dudes/birth/forks/local_path'

module Dude
  module Dudes
    module Birth
      module Forks
        describe LocalPath do
          describe '.path' do
            let(:path) { described_class.path('/fx', 'zim') }
            let(:want) { '/fx/CLAUDE.local.zim.md' }

            it('names the fork local') { expect(path).to eq(want) }
          end

          describe '.fork_of' do
            let(:fork) { described_class.fork_of(file) }

            context 'when the file is a fork local' do
              let(:file) { '/fx/CLAUDE.local.zim.md' }

              it('takes the fork name') { expect(fork).to eq('zim') }
            end

            context 'when the file is the root local' do
              let(:file) { '/fx/CLAUDE.local.md' }

              it('takes no fork') { expect(fork).to be_nil }
            end

            context 'when the fork name has a dot' do
              let(:file) { '/fx/CLAUDE.local.a.b.md' }

              it('takes the whole name') { expect(fork).to eq('a.b') }
            end
          end
        end
      end
    end
  end
end
