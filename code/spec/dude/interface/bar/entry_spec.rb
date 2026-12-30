require_relative '../../../spec_helper'
require 'dude/interface/bar'

module Dude
  module Interface
    describe Bar::Entry do
      let(:command) { '/opt/tools/dude bar' }
      let(:line) { { 'type' => 'command', 'command' => text, 'padding' => 2 } }
      let(:sut) { described_class.new(command, line) }

      context 'with no status line' do
        let(:line) { nil }
        let(:ours) do
          { 'type' => 'command', 'command' => command, 'padding' => 0 }
        end

        it('is gone') { expect(sut).to be_gone }
        it('is not ours') { expect(sut).not_to be_ours }
        it('is no other') { expect(sut).not_to be_other }
        it('is not aimed') { expect(sut).not_to be_aimed }
        it('aims a new line') { expect(sut.aim).to eq ours }
      end

      context 'with our line at this path' do
        let(:text) { command }

        it('is not gone') { expect(sut).not_to be_gone }
        it('is ours') { expect(sut).to be_ours }
        it('is no other') { expect(sut).not_to be_other }
        it('is aimed') { expect(sut).to be_aimed }
      end

      context 'with our line at another path' do
        let(:text) { '/old/dude bar' }
        let(:aimed) { line.merge('command' => command).to_a }

        it('is ours') { expect(sut).to be_ours }
        it('is not aimed') { expect(sut).not_to be_aimed }
        it('aims only the command, in place') do
          expect(sut.aim.to_a).to eq aimed
        end
      end

      context 'with the old word of our line' do
        let(:text) { '/old/dude status_line' }

        it('is ours') { expect(sut).to be_ours }
      end

      context 'with words before our path' do
        let(:text) { 'x /old/dude status_line' }

        it('is ours') { expect(sut).to be_ours }
      end

      context 'with the line of another tool' do
        let(:text) { '/usr/bin/tool status_line' }

        it('is another') { expect(sut).to be_other }
        it('is not aimed') { expect(sut).not_to be_aimed }
      end

      context 'with a command of one word' do
        let(:text) { 'x' }

        it('is another') { expect(sut).to be_other }
      end
    end
  end
end
