require_relative '../../spec_helper'
require_relative '../../../lib/dude/disk/folders'

describe Dude::Disk::Folders do
  include RR::DSL

  let(:folders) { described_class.new('/dew', '/fig') }
  let(:list) { %w[/dew/jobs/a /dew/dude/off/b /fig/c /dew/projects] }

  before do
    stub(File).directory? { |path| !path.end_with?('note') }
    stub(File).symlink? { |path| path.end_with?('link') }
    stub(Dir).children('/dew/jobs') { %w[a note link] }
    stub(Dir).children('/dew/dude/off') { %w[b] }
    stub(Dir).children('/fig') { %w[c] }
  end

  it('lists each folder to measure') { expect(folders.list).to eq(list) }

  context 'with no jobs' do
    before { stub(Dir).children('/dew/jobs') { raise Errno::ENOENT } }

    it('lists the others') { expect(folders.list).to eq(list.drop(1)) }
  end
end
