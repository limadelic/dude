require_relative '../../../../spec_helper'
require_relative '../../../../../lib/dude/dudes/birth/forks/local'

module Dude
  module Dudes
    module Birth
      module Forks
        describe Local do
          let(:sut) { described_class.new('otter ⑂ kit') }
          let(:path) { '/fixture/home/CLAUDE.local.kit.md' }
          let(:resolved) { path }
          let(:folder) { true }
          let(:there) { false }
          let(:text) { "# otter ⑂ kit\n" }

          before do
            stub(Local::Resolver).path_of(
              'otter ⑂ kit', known: true
            ) { resolved }
            stub(Files).directory?('/fixture/home') { folder }
            stub(Files).exist?(path) { there }
          end

          describe '#make' do
            context 'when the local is missing' do
              before { mock(Files).write(path, text) }

              it('writes the first line of the local') { sut.make }
            end

            context 'when nothing is written' do
              before { dont_allow(Files).write(path, text) }

              context 'when the local is there' do
                let(:there) { true }

                it 'keeps it' do
                  sut.make
                end
              end

              context 'when there is no path' do
                let(:resolved) { nil }

                it 'makes nothing' do
                  sut.make
                end
              end

              context 'when there is no folder' do
                let(:folder) { false }

                it 'makes nothing' do
                  sut.make
                end
              end
            end
          end

          describe '#drop' do
            before do
              stub(Files).write(path, text)
              stub(Files).mktmpdir { '/fixture/tmp' }
            end

            context 'when make wrote the file' do
              before do
                mock(Files).mv(path, '/fixture/tmp')
                sut.make
              end

              it('moves the file that make wrote') { sut.drop }
            end

            context 'when nothing is moved' do
              before { dont_allow(Files).mv(path, '/fixture/tmp') }

              it 'moves nothing if make wrote nothing' do
                sut.drop
              end

              context 'when the local was there' do
                let(:there) { true }

                before { sut.make }

                it 'moves nothing' do
                  sut.drop
                end
              end
            end
          end
        end
      end
    end
  end
end
