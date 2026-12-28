require_relative '../../../spec_helper'
require 'dude/uninstall/steps/bars'

module Dude
  class Uninstall
    class Steps
      describe Bars do
        let(:sut) { described_class.new('/h', '/f', mover:) }
        let(:result) { sut.run }
        let(:status) { Object.new }
        let(:stat) { Object.new }
        let(:mover) { Object.new }
        let(:now) { '{"input":"{}","window":null,"log":{},"models":{}}' }
        let(:texts) { {} }
        let(:names) { ['a-1.json'] }
        let(:listing) { names }
        let(:link) { false }
        let(:plain) { true }
        let(:exist) { true }
        let(:empty) { false }
        let(:ok) { true }
        let(:repo) { true }
        let(:marked) { false }
        let(:answer) { ['', '', status] }
        let(:git) { ['git', '-C', '/h/dude/bars', 'ls-files', '--', '.'] }

        before do
          stub(Files).directory?('/h/dude/bars') { exist }
          stub(Files).children('/h/dude/bars') { listing }
          stub(Files).empty?('/h/dude/bars') { empty }
          stub(status).success?.with_no_args { ok }
          stub(Shell).capture3(*git) { answer }
          stub(Files).symlink?('/h/dude/bars') { link }
          stub(Files).exist?(Pathname('/h/dude/bars/.git')) { repo }
          stub(Files).exist?(Pathname('/h/dude/.git')) { marked }
          stub(Files).exist?(Pathname('/h/.git')) { false }
          stub(Files).exist?(Pathname('/.git')) { false }
          names.each do |name|
            stub(Files).lstat(File.join('/h/dude/bars', name)) { stat }
          end
          stub(stat).file?.with_no_args { plain }
          names.each do |name|
            path = File.join('/h/dude/bars', name)
            stub(Files).read(path) { texts.fetch(path, now) }
          end
        end

        def moved(name)
          mock(mover).move(
            "/h/dude/bars/#{name}", "/f/dude/bars/#{name}"
          ) { true }
        end

        context 'with bar files that dude wrote' do
          before { dont_allow(Files).rmdir('/h/dude/bars') }

          context 'of every shape a past version wrote' do
            let(:names) { %w[a-1.json b-2.json c-3.json] }
            let(:texts) do
              {
                '/h/dude/bars/b-2.json' =>
                  '{"input":"{}","window":null,"log":{}}',
                '/h/dude/bars/c-3.json' => '{"input":"{}","window":null}'
              }
            end

            before { %w[a-1 b-2 c-3].each { moved("#{_1}.json") } }

            it('moves the bar files of every shape') { expect(result).to eq [] }
          end

          context 'as a leftover temp file' do
            let(:names) { ['a-1.json.tmp.42'] }

            before { moved('a-1.json.tmp.42') }

            it('moves a temp file that has a dude shape') do
              expect(result).to eq []
            end
          end

          context 'with a name of a bar file alone' do
            let(:names) { ['bar-one.json'] }

            before { moved('bar-one.json') }

            it('moves it and names nothing') { expect(result).to eq [] }
          end

          context 'beside a file of the user and a tracked one' do
            let(:names) { %w[bar-one.json bar-two.json mine.json b-2.json] }
            let(:answer) { ["b-2.json\n", '', status] }
            let(:texts) { { '/h/dude/bars/mine.json' => '{"mine":1}' } }

            before do
              moved('bar-one.json')
              moved('bar-two.json')
            end

            it('takes only the bars, no note') { expect(result).to eq [] }
          end

          context 'outside a repo, when git fails' do
            let(:repo) { false }
            let(:ok) { false }

            before { moved('a-1.json') }

            it('moves the bar file, as no repo tracks it') do
              expect(result).to eq []
            end
          end
        end

        context 'with a folder that cannot be read' do
          let(:listing) { raise Files::Refused }

          let(:note) { ['dude/bars (cannot read)'] }

          it('names the bars folder') { expect(result).to eq note }
        end

        context 'with the bars folder empty after the move' do
          let(:empty) { true }
          let(:names) { ['a-1.json'] }

          before do
            moved('a-1.json')
            mock(Files).rmdir('/h/dude/bars')
          end

          it('removes the bars folder') { expect(result).to eq [] }
        end

        context 'with bar files that stay' do
          before do
            dont_allow(mover).move
            dont_allow(Files).rmdir('/h/dude/bars')
          end

          context 'with a temp name that has other text' do
            let(:names) { ['a-1.json.tmp.42'] }
            let(:texts) { { '/h/dude/bars/a-1.json.tmp.42' => 'my notes' } }

            it('stays for a temp name with other text') do
              expect(result).to eq []
            end
          end

          context 'with a file that is not JSON or not an object' do
            let(:names) { %w[a-1.json b-2.json] }
            let(:texts) do
              {
                '/h/dude/bars/a-1.json' => 'nope',
                '/h/dude/bars/b-2.json' => '[1]'
              }
            end

            it('stays for it') { expect(result).to eq [] }
          end

          context 'with a name that is not a session id' do
            let(:names) { ['a.b.json'] }

            it('stays for it') { expect(result).to eq [] }
          end

          context 'with a bar file that cannot be read' do
            let(:names) { ['a-1.json'] }
            let(:now) { raise Files::Refused }

            it('stays for it') { expect(result).to eq [] }
          end

          context 'when git fails in a repo that marks the folder' do
            let(:repo) { false }
            let(:ok) { false }
            let(:marked) { true }

            it('stays for everything') { expect(result).to eq [] }
          end

          context 'with a hash of other keys under a bar name' do
            let(:names) { ['a-1.json'] }
            let(:texts) { { '/h/dude/bars/a-1.json' => '{"mine":1}' } }

            it('stays for it') { expect(result).to eq [] }
          end

          context 'with a file that git tracks' do
            let(:answer) { ["a-1.json\n", '', status] }

            it('stays for it') { expect(result).to eq [] }
          end

          context 'when git cannot run' do
            let(:answer) { nil }
            let(:note) { ['dude/bars (cannot read)'] }

            it('names the bars folder') { expect(result).to eq note }
          end

          context 'when git cannot be run for lack of permission' do
            let(:answer) { raise Files::Refused }
            let(:note) { ['dude/bars (cannot read)'] }

            it('names the bars folder') { expect(result).to eq note }
          end

          context 'when git fails inside a repo' do
            let(:ok) { false }

            it('stays for everything') { expect(result).to eq [] }
          end

          context 'when it is a file of the user' do
            let(:names) { ['mine.json'] }
            let(:texts) { { '/h/dude/bars/mine.json' => '{"mine":1}' } }

            it('keeps the file beside the bars') { expect(result).to eq [] }
          end

          context 'when it is a link to a bar file' do
            let(:plain) { false }

            it('leaves the link') { expect(result).to eq [] }
          end

          context 'when its name goes on after .json' do
            let(:names) { ['a-1.json.bak'] }

            it('leaves it') { expect(result).to eq [] }
          end

          context 'when there is no bars folder' do
            let(:exist) { false }

            it('names nothing') { expect(result).to eq [] }
          end

          context 'when the bars folder is a symlink' do
            let(:link) { true }

            it('does not touch it') { expect(result).to eq [] }
          end
        end

        context 'with the real objects of the defaults' do
          context 'with the default files' do
            let(:sut) { described_class.new('/h', '/f', mover:) }

            before { mock(Files).symlink?('/h/dude/bars') { true } }

            it('does not touch it') { expect(sut.run).to eq [] }
          end

          context 'with the default files and no folder' do
            let(:sut) { described_class.new('/h', '/f', mover:) }

            before do
              stub(Files).symlink?('/h/dude/bars') { false }
              mock(Files).directory?('/h/dude/bars') { false }
            end

            it('names nothing') { expect(sut.run).to eq [] }
          end

          context 'with the default mover' do
            let(:sut) { described_class.new('/h', '/f') }

            before do
              mock(Mover).move(
                '/h/dude/bars/a-1.json', '/f/dude/bars/a-1.json'
              ) { true }
            end

            it('moves the bar file by the real Mover') do
              expect(sut.run).to eq []
            end
          end
        end
      end
    end
  end
end
