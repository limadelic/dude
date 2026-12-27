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

    before do
      mock(process).spawn([file, file]) { 7 }
      mock(process).wait2(7) { [7, status] }
      stub(status).signaled? { false }
      stub(status).exitstatus { 3 }
    end

    it('gives its status') { expect(sut.run(file)).to eq 3 }
  end
end
