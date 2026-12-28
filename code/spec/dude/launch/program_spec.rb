require_relative '../../spec_helper'
require 'dude/launch/program'

module Dude
  module Launch
    describe Program do
      let(:sut) { described_class.new }

      before do
        stub(env)['PATH'] { '/lane:/bowling' }
        stub(env).gems { '/gems' }
      end

      describe '#find' do
        let(:found) { sut.find('xvcd') }

        before { stub(files).executable? { there.include?(_1) } }

        context 'when it is on the PATH' do
          let(:there) { %w[/bowling/xvcd] }

          it('finds it') { expect(found).to eq '/bowling/xvcd' }
        end

        context 'when it is not on the PATH, but in the gem folder' do
          let(:there) { %w[/gems/xvcd] }

          it('finds it') { expect(found).to eq '/gems/xvcd' }
        end

        context 'when it is in both' do
          let(:there) { %w[/gems/xvcd /lane/xvcd] }

          it('takes the PATH first') { expect(found).to eq '/lane/xvcd' }
        end

        context 'when it is in neither' do
          let(:there) { [] }

          it('finds nothing') { expect(found).to be_nil }
        end
      end

      describe '#run' do
        let(:file) { '/a b/xvcd' }
        let(:status) { Object.new }
        let(:run) { sut.run(file) }

        before do
          mock(Shell).launch([file, file]) { 7 }
          stub(status).signaled? { false }
          stub(status).exitstatus { 3 }
        end

        context 'when it ends on its own' do
          before { mock(Shell).wait(7) { status } }

          it('gives its status') { expect(run).to eq 3 }
        end

        %w[TERM HUP].each do |sig|
          context "when #{sig} comes while it waits" do
            before do
              mock(Shell).wait(7) { raise SignalException, sig }.ordered
              mock(Shell).kill(sig, 7).ordered
              mock(Shell).wait(7) { status }.ordered
            end

            it("sends #{sig} on to the child with its pid") { run }
            it('gives the status the child ends with') { expect(run).to eq 3 }
          end
        end

        context 'when INT comes while it waits' do
          before do
            mock(Shell).wait(7) { raise Interrupt }
            dont_allow(Shell).kill.with_any_args
          end

          it('lets Interrupt go up') do
            expect { run }.to raise_error(Interrupt)
          end
        end

        context 'when a second signal comes while it winds down' do
          before do
            mock(Shell).wait(7) { raise SignalException, 'TERM' }.ordered
            mock(Shell).kill('TERM', 7).ordered
            mock(Shell).wait(7) { raise SignalException, 'HUP' }.ordered
          end

          it('lets it go up') { expect { run }.to raise_error(SignalException) }
        end
      end
    end
  end
end
