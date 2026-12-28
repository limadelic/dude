require_relative '../../../spec_helper'
require 'dude/uninstall/steps/parked'

module Dude
  class Uninstall
    class Steps
      describe Parked do
        let(:sut) { described_class.new('/h', '/f', names, mover, git) }
        let(:result) { sut.run }
        let(:names) { ['ann'] }
        let(:mover) { Object.new }
        let(:git) { Object.new }
        let(:text) { '{"ann":{}}' }
        let(:tracked) { false }
        let(:folders) { [] }
        let(:links) { [] }
        let(:kids) { [] }
        let(:empty) { [] }
        let(:off) { '/h/dude/off' }
        let(:job) { '/h/dude/off/j1' }

        before do
          stub(git).tracked?('/h/dude/off.json') { tracked }
          stub(Files).read('/h/dude/off.json', encoding: 'UTF-8') { text }
          stub(Files).directory? { folders.include?(_1) }
          stub(Files).symlink? { links.include?(_1) }
          stub(Files).children(off) { kids }
          stub(Files).empty? { empty.include?(_1) }
        end

        def moved(ok = true)
          mock(mover).move('/h/dude/off.json', '/f/dude/off.json') { ok }
        end

        context 'when every dude went' do
          before { moved }

          it('moves off.json and names nothing') { expect(result).to eq [] }
        end

        context 'with a job folder that no entry owns' do
          let(:kids) { ['j9'] }
          let(:folders) { [off, '/h/dude/off/j9'] }
          let(:note) { ['dude/off/j9 (session files)'] }

          before do
            moved
            dont_allow(Files).rmdir
          end

          it('names the job folder and keeps it') { expect(result).to eq note }
        end

        context 'when off.json cannot move and a job folder stays' do
          let(:kids) { ['j9'] }
          let(:folders) { [off, '/h/dude/off/j9'] }
          let(:job9) { 'dude/off/j9 (session files)' }
          let(:both) { ['dude/off.json (cannot move)', job9] }

          before do
            moved(false)
            dont_allow(Files).rmdir
          end

          it('names off.json before the job folder') do
            expect(result).to eq both
          end
        end

        context 'with job folders that stay, in no order' do
          let(:kids) { %w[j3 j2 j1] }
          let(:folders) { [off, job, '/h/dude/off/j2', '/h/dude/off/j3'] }
          let(:empty) { [job] }
          let(:stay) { %w[j2 j3].map { "dude/off/#{_1} (session files)" } }

          before do
            moved
            mock(Files).rmdir(job) { kids.delete('j1') }
          end

          it('names the job folders that stay, sorted') do
            expect(result).to eq stay
          end
        end

        context 'with an empty job folder and an empty off folder' do
          let(:kids) { ['j1'] }
          let(:folders) { [off, job] }
          let(:empty) { [job, off] }

          before do
            moved
            mock(Files).rmdir(job) { kids.delete('j1') }
            mock(Files).rmdir(off)
          end

          it('removes the job folder and the off folder') do
            expect(result).to eq []
          end
        end

        context 'with an empty off folder and no job folder' do
          let(:names) { [] }
          let(:text) { '{}' }
          let(:folders) { [off] }
          let(:empty) { [off] }

          before do
            dont_allow(mover).move
            mock(Files).rmdir(off)
          end

          it('removes the off folder') { expect(result).to eq [] }
        end

        context 'with no off folder on disk' do
          before do
            moved
            dont_allow(Files).rmdir
          end

          it('names nothing and removes nothing') { expect(result).to eq [] }
        end

        context 'when off.json cannot move' do
          let(:note) { ['dude/off.json (cannot move)'] }

          before { moved(false) }

          it('names off.json') { expect(result).to eq note }
        end

        context 'when a parked dude stays' do
          let(:text) { '{"ann":{},"bob":{}}' }

          before { dont_allow(mover).move }

          it('keeps off.json') { expect(result).to eq [] }
        end

        context 'with an empty off.json' do
          let(:names) { [] }
          let(:text) { '{}' }

          before { dont_allow(mover).move }

          it('keeps it') { expect(result).to eq [] }
        end

        context 'with an off.json of the user' do
          let(:names) { [] }
          let(:text) { '{"mine":1}' }

          before { dont_allow(mover).move }

          it('leaves it, with no note') { expect(result).to eq [] }
        end

        context 'with an off.json that git tracks' do
          let(:tracked) { true }

          before { dont_allow(mover).move }

          it('leaves it, with no note') { expect(result).to eq [] }
        end

        context 'with an off.json that is not JSON' do
          let(:text) { 'my notes' }

          before { dont_allow(mover).move }

          it('leaves it, with no note') { expect(result).to eq [] }
        end

        context 'with no off.json' do
          before do
            stub(Files).text('/h/dude/off.json', encoding: 'UTF-8') { nil }
            dont_allow(mover).move
          end

          it('names nothing') { expect(result).to eq [] }
        end

        context 'with a job folder that has files' do
          let(:text) { '{}' }
          let(:kids) { ['j1'] }
          let(:folders) { [off, job] }
          let(:note) { ['dude/off/j1 (session files)'] }

          before do
            dont_allow(mover).move
            dont_allow(Files).rmdir
          end

          it('keeps the job folder, named once') { expect(result).to eq note }
        end

        context 'with a job folder that is a link' do
          let(:text) { '{}' }
          let(:kids) { ['j1'] }
          let(:folders) { [off, job] }
          let(:links) { [job] }
          let(:note) { ['dude/off/j1 (session files)'] }
          let(:empty) { [job] }

          before do
            dont_allow(mover).move
            dont_allow(Files).rmdir
          end

          it('keeps the link') { expect(result).to eq note }
        end

        context 'when the off folder is a link' do
          let(:names) { [] }
          let(:kids) { ['j1'] }
          let(:folders) { [off] }
          let(:links) { [off] }

          before do
            dont_allow(mover).move
            dont_allow(Files).rmdir
            dont_allow(Files).children(off)
          end

          it('does not look in it') { expect(result).to eq [] }
        end

        context 'when a file stands where the off folder should be' do
          let(:kids) { ['j9'] }

          before do
            moved
            dont_allow(Files).rmdir
          end

          it('names nothing and removes nothing') { expect(result).to eq [] }
        end

        context 'with the real objects of the defaults' do
          context 'with a Mover that moves off.json' do
            let(:sut) { described_class.new('/h', '/f', names) }

            before do
              stub(GitCheck).new { git }
              mock(Mover)
                .move('/h/dude/off.json', '/f/dude/off.json') { true }
            end

            it('moves it') { expect(result).to eq [] }
          end

          context 'with a GitCheck that says git tracks off.json' do
            let(:sut) { described_class.new('/h', '/f', names) }
            let(:tracked) { true }

            before do
              mock(GitCheck).new { git }
              dont_allow(Mover).move
            end

            it('leaves it') { expect(result).to eq [] }
          end
        end
      end
    end
  end
end
