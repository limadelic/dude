require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/local/section/moved_fork'

module Dude
  module Local
    module Section
      describe MovedFork do
        let(:sut) { described_class.new(home, old_name, new_name) }
        let(:home) { '/fixture/fig/.claude/silos/otter' }
        let(:old_name) { 'otter ⑂ dew' }
        let(:new_name) { 'otter ⑂ mist' }
        let(:dew_path) { "#{home}/CLAUDE.local.dew.md" }
        let(:mist_path) { "#{home}/CLAUDE.local.mist.md" }
        let(:bak) { "#{mist_path}.bak" }
        let(:disk) { { dew_path => 'dew' } }
        let(:written) do
          sut.call
          disk
        end

        before do
          stub(Files).exist? { |path| disk.key?(path) }
          stub(Files).read { |path| disk.fetch(path) }
          stub(Files).write { |path, text| disk[path] = text }
          stub(Files).mv { |from, to| disk[to] = disk.delete(from) }
        end

        describe 'call' do
          let(:act) { written.values_at(mist_path, dew_path) }
          let(:pair) { ['dew', nil] }

          it('moves the local to the new name') { expect(act).to eq(pair) }

          context 'when the new name has a local' do
            let(:disk) { { dew_path => 'dew', mist_path => 'old' } }
            let(:act) { written.values_at(mist_path, bak) }
            let(:pair) { %w[dew old] }

            it('puts that local aside') { expect(act).to eq(pair) }
          end

          context 'when only the parent is renamed' do
            let(:old_name) { 'otter' }
            let(:new_name) { 'wren' }

            it('moves nothing') { expect(written.keys).to eq([dew_path]) }
          end

          context 'with the title of the fork' do
            let(:disk) { { dew_path => "# otter ⑂ dew\n" } }
            let(:act) { written[mist_path] }

            it('retitles the local') { expect(act).to eq("# otter ⑂ mist\n") }
          end

          context 'with a local that a person titled' do
            let(:disk) { { dew_path => "# my dew\n" } }
            let(:act) { written[mist_path] }

            it('keeps the title') { expect(act).to eq("# my dew\n") }
          end

          context 'when the fork is renamed under a renamed parent' do
            let(:new_name) { 'wren ⑂ dew' }
            let(:disk) { { dew_path => "# otter ⑂ dew\n" } }
            let(:act) { written[dew_path] }

            it('retitles the local') { expect(act).to eq("# wren ⑂ dew\n") }
          end
        end
      end
    end
  end
end
