require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dudes/sleep/parked'
require_relative '../../../../lib/dude/local/recap/lock'

module Dude
  module Dudes
    module Sleep
      describe Parked do
        let(:sut) { described_class.new(path) }
        let(:path) { '/fixture/.claude/dude/off.json' }
        let(:home_off) { '/fixture/.claude/dude/off.json' }
        let(:disk) { {} }
        let(:flags) { ['--model', 'opus'] }
        let(:fig) { { 'id' => 'f1', 'cwd' => '/fig' } }
        let(:oak) { { 'id' => 'o1', 'cwd' => '/oak' } }

        before do
          stub(Files).json(path) { disk }
          stub(Files).save(path, anything) { |_, data| disk.replace(data) }
          stub(Local::Recap::Lock).key(path) { 'key' }
          stub(Local::Recap::Lock).new('key') { held }
          stub(held).call { |&block| block.call }
        end

        let(:held) { Object.new }

        describe 'the lock' do
          before { mock(Local::Recap::Lock).new('key') { held } }

          it('is held for a change') { sut.put('fig', fig) }
        end

        describe '.new' do
          before do
            stub(Env).claude { '/fixture/.claude' }
            mock(Files).json(home_off)
          end

          it('opens the off file in the home folder') do
            described_class.new.read
          end
        end

        describe '#read' do
          context 'when there is no file' do
            before { stub(Files).json(path) { nil } }

            it('reads a missing file as empty') { expect(sut.read).to eq({}) }
          end

          context 'when the file has a row' do
            before { disk.merge!('fig' => fig) }

            it('reads the rows in the file') do
              expect(sut.read).to eq('fig' => fig)
            end
          end
        end

        describe '#save' do
          before { disk.merge!('oak' => oak) }

          context 'with no flags' do
            before { mock(Files).save(path, { 'oak' => oak, 'fig' => fig }) }

            it('keeps the other rows') { sut.save('fig', 'f1', '/fig') }
          end

          context 'with flags' do
            before do
              mock(Files).save(
                path, { 'oak' => oak, 'fig' => fig.merge('flags' => flags) }
              )
            end

            it('keeps the flags') { sut.save('fig', 'f1', '/fig', flags) }
          end

          context 'with keep' do
            let(:keep) { { 'job' => 'j1' } }

            before do
              mock(Files).save(
                path, { 'oak' => oak, 'fig' => fig.merge('job' => 'j1') }
              )
            end

            it('keeps the extra keys') do
              sut.save('fig', 'f1', '/fig', nil, keep)
            end
          end
        end

        describe '#forget' do
          context 'when the file has the row' do
            before do
              disk.merge!('fig' => fig, 'oak' => oak)
              mock(Files).save(path, { 'oak' => oak })
            end

            it('deletes the row') { sut.forget('fig') }
          end

          context 'when the row is not there' do
            before do
              disk.merge!('oak' => oak)
              dont_allow(Files).save
            end

            it('writes nothing') { sut.forget('fig') }
          end
        end

        describe '#delete' do
          before do
            disk.merge!('fig' => fig, 'oak' => oak)
            mock(Files).save(path, { 'oak' => oak })
          end

          it('deletes only the named row') { sut.delete('fig') }
        end

        describe '#put' do
          before do
            disk.merge!('oak' => oak)
            mock(Files).save(path, { 'oak' => oak, 'fig' => fig })
          end

          it('adds the row under the name') { sut.put('fig', fig) }
        end

        describe '#rename' do
          let(:home) { '/fixture/fig/.claude/silos/fig' }
          let(:target) { '/fixture/fig/.claude/silos/wren' }
          let(:homes) { { home => target } }
          let(:agents) { { 'fig' => 'wren' } }
          let(:names) { { 'fig' => 'wren' } }

          before { disk.merge!('fig' => fig, 'oak' => oak) }

          def rename
            sut.rename(names, homes, agents)
          end

          context 'with a cwd outside the home' do
            before { mock(Files).save(path, { 'wren' => fig, 'oak' => oak }) }

            it('changes the key and keeps the cwd') { rename }
          end

          context 'with a cwd in the moved home' do
            let(:fig) { { 'id' => 'f1', 'cwd' => home } }
            let(:moved) { { 'id' => 'f1', 'cwd' => target } }

            before { mock(Files).save(path, { 'wren' => moved, 'oak' => oak }) }

            it('moves the cwd to the new home') { rename }
          end

          context 'with a label and an origin' do
            let(:fig) do
              {
                'id' => 'f1', 'cwd' => home, 'label' => "#{home}/work",
                'originCwd' => '/made/origin  🎳'
              }
            end
            let(:moved) do
              {
                'id' => 'f1', 'cwd' => target, 'label' => "#{target}/work",
                'originCwd' => '/made/origin  🎳'
              }
            end

            before { mock(Files).save(path, { 'wren' => moved, 'oak' => oak }) }

            it('moves the label and keeps the origin') { rename }
          end

          context 'with a display label that is not a path' do
            let(:label) { '/made/label  🎳' }
            let(:fig) { { 'id' => 'f1', 'cwd' => home, 'label' => label } }
            let(:moved) { { 'id' => 'f1', 'cwd' => target, 'label' => label } }

            before { mock(Files).save(path, { 'wren' => moved, 'oak' => oak }) }

            it('keeps the display label') { rename }
          end

          context 'with a row that has flags' do
            let(:fig) do
              {
                'id' => 'f1', 'cwd' => '/fig',
                'flags' => [
                  '--name', 'fig', '--add-dir', home, '--agent', 'fig'
                ]
              }
            end
            let(:moved) do
              {
                'id' => 'f1', 'cwd' => '/fig',
                'flags' => [
                  '--name', 'wren', '--add-dir', target, '--agent', 'wren'
                ]
              }
            end

            before do
              stub(Files).identical?(home, home) { true }
              mock(Files).save(path, { 'wren' => moved, 'oak' => oak })
            end

            it('gives the row the renamed flags') { rename }
          end

          context 'with a row that has no flags' do
            before { mock(Files).save(path, { 'wren' => fig, 'oak' => oak }) }

            it('keeps the row without a flags key') { rename }
          end

          context 'with a row that has no cwd' do
            let(:fig) { { 'id' => 'f1', 'cwd' => nil } }

            before { mock(Files).save(path, { 'wren' => fig, 'oak' => oak }) }

            it('keeps the null cwd') { rename }
          end

          context 'with the row of another dude that has flags' do
            let(:oak) do
              {
                'id' => 'o1', 'cwd' => '/oak',
                'flags' => [
                  '--name', 'oak', '--add-dir', home, '--agent', 'fig'
                ]
              }
            end

            before { mock(Files).save(path, { 'wren' => fig, 'oak' => oak }) }

            it('keeps the row of the other dude') { rename }
          end

          context 'when there is no file' do
            before do
              stub(Files).json(path) { nil }
              dont_allow(Files).save
            end

            it('writes nothing') { rename }
          end
        end
      end
    end
  end
end
