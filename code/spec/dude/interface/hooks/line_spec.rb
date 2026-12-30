require_relative '../../../spec_helper'
require 'dude/interface/hooks'

module Dude
  module Interface
    describe Hooks::Line do
      let(:bin) { '/opt/tools/dude' }
      let(:sut) { described_class.new(bin, Hooks::RECAP) }
      let(:bare) { { 'type' => 'command', 'command' => 'dude recap' } }
      let(:mine) { { 'type' => 'command', 'command' => 'mine save' } }
      let(:prompt) { { 'type' => 'prompt', 'prompt' => 'mine' } }
      let(:words) { { 'type' => 'command', 'command' => 'dude recap extra' } }
      let(:ours) { { 'type' => 'command', 'command' => "#{bin} recap" } }

      let(:other) { { 'type' => 'command', 'command' => '/x/mydude recap' } }
      let(:slow) { { 'timeout' => 300 } }
      let(:slow_bare) { bare.merge(slow) }
      let(:slow_ours) { ours.merge(slow) }
      let(:rich) { bare.merge('async' => true) }
      let(:slow_rich) { rich.merge(slow) }
      let(:slow_other) { bare.merge('timeout' => 9) }
      let(:both) { group(slow_bare, slow_other) }
      let(:first) { place(group(mine), group(bare)) }
      let(:last_of) { place(group(mine.merge(slow)), group(bare)).last }
      let(:hook_of) { place(group(mine.merge(slow), bare)).dig(0, 'hooks', 1) }

      def place(*groups) = sut.place(groups)

      def group(*hooks) = { 'hooks' => hooks }

      def manual(*hooks) = { 'matcher' => 'manual', 'hooks' => hooks }

      def under(matcher, command)
        group('type' => 'command', 'command' => command)
          .merge('matcher' => matcher)
      end

      it 'adds one bare group when there is no recap' do
        expect(place).to eq([group(ours)])
      end

      it(
        'keeps the first bare group in place and aims it'
      ) { expect(first).to eq([group(mine), group(ours)]) }

      it 'takes a bare line out of a matcher group and keeps its user hook' do
        expect(place(manual(mine, bare))).to eq([manual(mine), group(ours)])
      end

      it 'keeps a recap with words' do
        expect(place(manual(words))).to eq([manual(words), group(ours)])
      end

      it 'keeps a user hook with no command' do
        expect(place(group(prompt))).to eq([group(prompt), group(ours)])
      end

      it 'keeps one bare group when two bare groups have no matcher' do
        expect(place(group(bare), group(bare))).to eq([group(ours)])
      end

      it 'keeps the user hook in its group and ours once' do
        expect(place(group(mine, bare), group(bare))).to eq([group(mine, ours)])
      end

      [
        ['/opt/tools/dude recap', 'auto|manual'],
        ['dude recap', 'auto|manual'],
        ['/opt/homebrew/bin/dude recap', 'auto|manual'],
        ['/opt/tools/dude recap', 'auto'],
        ['/opt/homebrew/bin/dude recap', 'manual']
      ].each do |command, matcher|
        it "moves #{command} out of #{matcher} to one bare line" do
          expect(place(under(matcher, command))).to eq([group(ours)])
        end
      end

      it 'keeps the recap of another program' do
        expect(place(group(other))).to eq([group(other), group(ours)])
      end

      it(
        'does not take the timeout of a user group'
      ) { expect(last_of).to eq(group(ours)) }

      it(
        'does not take the timeout of a user hook beside it'
      ) { expect(hook_of).to eq(ours) }

      it 'keeps the timeout of only the second recap' do
        expect(place(group(bare), group(slow_bare))).to eq([group(slow_ours)])
      end

      it 'takes only the timeout from another recap' do
        expect(place(manual(slow_rich), group(bare))).to eq([group(slow_ours)])
      end

      it('drops the second recap') do
        expect(place(both)).to eq([group(slow_ours)])
      end

      it 'makes one of two recaps in one group' do
        expect(place(group(bare, bare))).to eq([group(ours)])
      end

      it 'keeps the other keys of our line' do
        expect(place(group(rich))).to eq([group(ours.merge('async' => true))])
      end

      it 'moves a recap out of an empty matcher' do
        expect(place(under('', 'dude recap'))).to eq([group(ours)])
      end

      it 'takes every bare line out on clear and drops empty groups' do
        expect(sut.clear([manual(bare), group(mine)])).to eq([group(mine)])
      end
    end
  end
end
