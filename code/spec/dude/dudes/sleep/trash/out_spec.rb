require_relative '../../../../spec_helper'
require_relative '../../../../../lib/dude/dudes/sleep/trash/out'

module Dude
  module Dudes
    module Sleep
      describe Trash::Out do
        let(:sut) { described_class.new('otter', 'o1', roster, off, home) }
        let(:roster) { { 'id' => 'o1', 'dom' => 'plum' } }
        let(:off) { { 'id' => 'o1', 'cwd' => '/fixture' } }
        let(:home) { '/fixture/.claude/dudes/otter' }
        let(:folder) { '/tmp/dude/off/rm/o1' }
        let(:row) { { 'name' => 'otter', 'roster' => roster, 'off' => off } }

        before do
          stub(Env).fetch('DUDE_SCRATCH', '/tmp/dude/off') { '/tmp/dude/off' }
          stub(Files).exist?(folder) { false }
          stub(Files).exist?(home) { true }
        end

        describe '#put' do
          context 'when the id has no folder yet' do
            before do
              mock(Files).mkdir_p(folder, mode: 0o700).ordered
              mock(Files).save("#{folder}/row.json", row).ordered
              mock(Files).mv(home, "#{folder}/home").ordered
            end

            it('saves the row, then moves the home in') { sut.put }
          end

          context 'when the row cannot be saved' do
            before do
              stub(Files).mkdir_p(folder, mode: 0o700)
              stub(Files).save { raise 'no disk' }
              dont_allow(Files).mv
            end

            it('leaves the home where it is') do
              expect { sut.put }.to raise_error('no disk')
            end
          end

          context 'when the row has no id' do
            let(:sut) { described_class.new('otter', nil, roster, off, home) }
            let(:folder) { '/tmp/dude/off/rm/otter' }

            before do
              mock(Files).mkdir_p(folder, mode: 0o700)
              mock(Files).save("#{folder}/row.json", row)
              mock(Files).mv(home, "#{folder}/home")
            end

            it('takes the name of the dude for the folder') { sut.put }
          end

          context 'when the dude has no home of its own' do
            let(:home) { nil }

            before do
              mock(Files).mkdir_p(folder, mode: 0o700)
              mock(Files).save("#{folder}/row.json", row)
              dont_allow(Files).mv
            end

            it('keeps the row and leaves the folder where it is') { sut.put }
          end

          context 'when an old folder of the id is in the trash' do
            before do
              stub(Files).exist?(folder) { true }
              stub(Files).mktmpdir { '/tmp/old' }
              mock(Files).mv(folder, '/tmp/old')
              mock(Files).mkdir_p(folder, mode: 0o700)
              mock(Files).mv(home, "#{folder}/home")
              mock(Files).save("#{folder}/row.json", row)
            end

            it('moves the old folder out, then puts the new one in') { sut.put }
          end
        end
      end
    end
  end
end
