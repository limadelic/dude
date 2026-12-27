require_relative '../../spec_helper'
require 'dude/launch/program'

describe Dude::Launch::Program do
  include RR::DSL

  let(:files) { Object.new }
  let(:process) { Object.new }
  let(:places) { { path: '/lane:/bowling', gems: '/gems' } }
  let(:sut) { described_class.new(**places, files:, process:) }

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
    let(:hush) { Object.new }
    let(:run) { sut.run(file, hush:) }

    before do
      stub(hush).run { |&work| work.call }
      mock(process).spawn([file, file]) { 7 }
      stub(status).signaled? { false }
      stub(status).exitstatus { 3 }
    end

    context 'when it ends on its own' do
      before { mock(process).wait2(7) { [7, status] } }

      it('gives its status') { expect(run).to eq 3 }
    end

    %w[INT TERM HUP].each do |sig|
      context "when #{sig} comes while it waits" do
        before do
          mock(process).wait2(7) { raise SignalException, sig }.ordered
          mock(process).kill(sig, 7).ordered
          mock(process).wait2(7) { [7, status] }.ordered
        end

        it("passes #{sig} on, then gives its status") { expect(run).to eq 3 }
      end
    end

    context 'when the child has ended already' do
      before do
        mock(process).wait2(7) { raise SignalException, 'TERM' }.ordered
        mock(process).kill('TERM', 7) { raise Errno::ESRCH }.ordered
        mock(process).wait2(7) { [7, status] }.ordered
      end

      it('still gives its status') { expect(run).to eq 3 }
    end
  end
end
