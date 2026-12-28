require_relative '../../../../lib/dude/env'
require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dudes/resume/disk'

describe Dude::Dudes::Resume::Disk do
  include RR::DSL

  let(:sut) { described_class.new }
  let(:file) { File.expand_path(__FILE__) }
  let(:folder) { File.dirname(file) }
  let(:pattern) { "#{folder}/disk_*" }

  it('says a file is a file') { expect(sut.file?(file)).to be(true) }

  it('says a folder is not a file') { expect(sut.file?(folder)).to be(false) }

  it('lists the matching files') { expect(sut.glob(pattern)).to eq([file]) }

  context 'when the file has a text' do
    before { stub(files).read(file) { 'text' } }

    it('reads the text of a file') { expect(sut.read(file)).to eq('text') }
  end

  context 'when the file has a time' do
    before { stub(files).mtime(file) { Time.at(7) } }

    it('gives its mtime') { expect(sut.mtime(file)).to eq(Time.at(7)) }
  end
end
