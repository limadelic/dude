require_relative '../../spec_helper'
require_relative '../../../lib/dude/dudes/locator'

module Dude
  module Dudes
    describe Locator do
      let(:sut) { described_class.new(home, base) }
      let(:home) { '/fixture/home' }
      let(:base) { 'silo' }
      let(:user) { '/user' }
      let(:dudes) { "#{home}/.claude/dudes" }
      let(:folders) { [] }

      before do
        stub(env).home { user }
        stub(files).exist?(anything) { false }
        stub(files).directory?(anything) { false }
        folders.each { |path| stub(files).directory?(path) { true } }
      end

      describe '#found' do
        it('takes no home when none is there') { expect(sut.found).to be_nil }

        context 'when the base is a folder' do
          let(:base) { 'brimlo' }
          let(:want) { "#{dudes}/brimlo" }
          let(:folders) { [want] }

          it('takes the base folder') { expect(sut.found).to eq(want) }
        end

        context 'when the base has a local' do
          let(:base) { 'plum.kano' }
          let(:want) { "#{dudes}/plum.kano" }

          before { stub(files).exist?("#{want}/CLAUDE.local.md") { true } }

          it('takes the base home') { expect(sut.found).to eq(want) }
        end

        context 'when only the role has a local' do
          let(:base) { 'plum.kano' }
          let(:want) { "#{dudes}/kano" }

          before { stub(files).exist?("#{want}/CLAUDE.local.md") { true } }

          it('takes the role home') { expect(sut.found).to eq(want) }
        end

        context 'when only the base is a folder' do
          let(:base) { 'plum.kano' }
          let(:want) { "#{dudes}/plum.kano" }
          let(:folders) { [want] }

          it('takes the base folder') { expect(sut.found).to eq(want) }
        end

        context 'when the base and the role are folders' do
          let(:base) { 'plum.kano' }
          let(:want) { "#{dudes}/plum.kano" }
          let(:folders) { [want, "#{dudes}/kano"] }

          it('takes the base first') { expect(sut.found).to eq(want) }
        end

        context 'when the role and the user home are folders' do
          let(:base) { 'plum.kano' }
          let(:want) { "#{dudes}/kano" }
          let(:folders) { [want, "#{user}/.claude/dudes/kano"] }

          it('takes the role first') { expect(sut.found).to eq(want) }
        end

        context 'when all three homes are folders' do
          let(:base) { 'plum.kano' }
          let(:want) { "#{dudes}/plum.kano" }
          let(:folders) do
            [want, "#{dudes}/kano", "#{user}/.claude/dudes/kano"]
          end

          it('takes the base first') { expect(sut.found).to eq(want) }
        end

        context 'when only the user home is a folder' do
          let(:home) { '/fixture/dom' }
          let(:base) { 'code' }
          let(:want) { "#{user}/.claude/dudes/code" }
          let(:folders) { [want] }

          it('takes the user home') { expect(sut.found).to eq(want) }
        end
      end

      describe '#idol' do
        context 'when the role folder is missing' do
          let(:base) { 'plum.kano' }

          it('takes no idol') { expect(sut.idol).to be_nil }
        end

        context 'when the role folder is there' do
          let(:base) { 'plum.kano' }
          let(:want) { "#{dudes}/kano" }
          let(:folders) { [want] }

          it('takes the role folder') { expect(sut.idol).to eq(want) }
        end

        context 'when the base has a dot' do
          let(:base) { 'dude.kent' }
          let(:want) { "#{dudes}/kent" }
          let(:folders) { [want] }

          it('takes the last part') { expect(sut.idol).to eq(want) }
        end

        context 'when the base has two dots' do
          let(:base) { 'a.b.c' }
          let(:want) { "#{dudes}/c" }
          let(:folders) { [want] }

          it('takes the last part') { expect(sut.idol).to eq(want) }
        end

        context 'when the base has no dot' do
          let(:base) { 'kent' }
          let(:want) { "#{dudes}/kent" }
          let(:folders) { [want] }

          it('takes the whole base') { expect(sut.idol).to eq(want) }
        end
      end

      describe '#owner' do
        let(:home) { '/fixture/rec' }
        let(:base) { 'pdd' }
        let(:beside) { '/fixture/pdd' }
        let(:inside) { "#{dudes}/pdd" }

        it('takes no owner when none has one') { expect(sut.owner).to be_nil }

        context 'when the folder beside the home has a local' do
          before do
            stub(files).exist?("#{beside}/CLAUDE.local.md") { true }
            stub(files).exist?("#{inside}/CLAUDE.local.md") { true }
          end

          it('takes the beside folder') { expect(sut.owner).to eq(beside) }
        end

        context 'when only the base home has a local' do
          before { stub(files).exist?("#{inside}/CLAUDE.local.md") { true } }

          it('takes the base home') { expect(sut.owner).to eq(inside) }
        end
      end
    end
  end
end
