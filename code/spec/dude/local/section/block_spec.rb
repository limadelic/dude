require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/local/section/block'

module Dude
  module Local
    describe Section::Block do
      let(:sut) { described_class.new('otter', dudes, dir) }
      let(:dir) { '/fixture/fig/.claude/silos/otter' }
      let(:dew_row) { { 'id' => 'o2', 'fork' => 'dew', 'parent' => 'otter' } }
      let(:fog_row) { { 'id' => 'o3', 'fork' => 'fog', 'parent' => 'otter' } }
      let(:dudes) do
        {
          'otter' => { 'id' => 'o1', 'type' => 'core' },
          'otter ⑂ dew' => dew_row,
          'lark' => { 'id' => 'l1', 'type' => 'core' },
          'lark ⑂ dew' => { 'id' => 'l2', 'fork' => 'dew', 'parent' => 'lark' }
        }
      end
      let(:dew_path) { "#{dir}/CLAUDE.local.dew.md" }
      let(:fog_path) { "#{dir}/CLAUDE.local.fog.md" }
      let(:head) { ["## Locals\n", "\n"] }
      let(:dew) { "- dew: #{dew_path}\n" }
      let(:fog) { "- fog: #{fog_path}\n" }
      let(:want) { [*head, dew, "\n"] }

      before do
        stub(Resolver).fork_path(dir, 'dew') { dew_path }
      end

      it('lists the core fork, not other dudes') do
        expect(sut.lines).to eq(want)
      end

      context 'with a second live fork' do
        let(:dudes) { super().merge('otter ⑂ fog' => fog_row) }
        let(:want) { [*head, dew, fog, "\n"] }

        before { stub(Resolver).fork_path(dir, 'fog') { fog_path } }

        it('lists the live forks in roster order') do
          expect(sut.lines).to eq(want)
        end
      end

      context 'with the fork removed' do
        let(:dew_row) do
          {
            'id' => 'o2', 'fork' => 'dew',
            'parent' => 'otter', 'removed' => true
          }
        end

        it('leaves out a removed fork') { expect(sut.lines).to eq([]) }
      end

      context 'with no fork of the core' do
        let(:dudes) { super().except('otter ⑂ dew') }

        it('is empty without a live fork') { expect(sut.lines).to eq([]) }
      end
    end
  end
end
