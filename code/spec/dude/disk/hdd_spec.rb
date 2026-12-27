require_relative '../../spec_helper'
require_relative '../../../lib/dude/disk/hdd'

describe Dude::Disk::Hdd do
  include RR::DSL

  let(:launcher) { Object.new }
  let(:measured) { Object.new }
  let(:shown) { expect { described_class.new(measured, launcher).run } }

  context 'with a measurement' do
    before do
      stub(Dude::Disk::Report).new(measured) { 'free  116 GB' }
      dont_allow(launcher).start
    end

    it('prints it') { shown.to output("free  116 GB\n").to_stdout }
  end

  context 'with none' do
    let(:measured) { nil }

    before { mock(launcher).start }

    it('says so') { shown.to output("no measurement yet\n").to_stdout }
  end
end
