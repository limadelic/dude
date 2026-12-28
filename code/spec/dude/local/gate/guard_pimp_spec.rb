require_relative '../../../spec_helper'
require 'dude/local/gate/guard'

module Dude
  module Local
    module Gate
      describe Guard do
        let(:cwd) { '/dew' }
        let(:claude) { '/dew/.claude' }
        let(:own) { '/dew/.claude/silos/pimp/CLAUDE.local.md' }
        let(:file) { '/dew/CLAUDE.local.md' }
        let(:input) do
          {
            'session_id' => 'sid', 'cwd' => cwd, 'tool_name' => 'Write',
            'tool_input' => { 'file_path' => file }
          }
        end
        let(:resolver) { Object.new }
        let(:location) { Object.new }
        let(:refusal) { Object.new }
        let(:text) do
          'Blocked: you can only write your own local: ' \
      '/dew/.claude/silos/pimp/CLAUDE.local.md. Send the line to the dude ' \
      'that owns /dew/CLAUDE.local.md.'
        end
        let(:sut) { described_class.new(input, claude) }

        before do
          mock(Resolver).new(input, claude) { resolver }
          stub(resolver).path { own }
          stub(Location).new(cwd) { location }
          stub(location).expand(file) { file }
          stub(location).real(file) { file }
          stub(location).real(own) { own }
        end

        context 'when pimp writes the root local' do
          before do
            mock(Refusal).new(own, file) { refusal }
            stub(refusal).text { text }
          end

          it('refuses the write') { expect(sut.refusal).to eq(text) }
        end

        context 'when pimp writes its own local' do
          let(:file) { own }

          before { dont_allow(Refusal).new }

          it('allows the write') { expect(sut.refusal).to be_nil }
        end

        context 'when the dude dir exists without a local' do
          let(:own) { '/dew/.claude/silos/plum.kano/CLAUDE.local.md' }
          let(:text) do
            'Blocked: you can only write your own local: ' \
        '/dew/.claude/silos/plum.kano/CLAUDE.local.md. Send the line to the ' \
        'dude that owns /dew/CLAUDE.local.md.'
          end

          before do
            mock(Refusal).new(own, file) { refusal }
            stub(refusal).text { text }
          end

          it('refuses the root local') { expect(sut.refusal).to eq(text) }
        end
      end
    end
  end
end
