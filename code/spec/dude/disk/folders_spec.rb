require_relative '../../spec_helper'
require_relative '../../../lib/dude/disk/folders'

describe Dude::Disk::Folders do
  let(:folders) { described_class.new('/fig') }
  let(:list) { %w[/dew/jobs/a /dew/dude/off/b /fig/c /dew/projects] }

  before do
    stub(env).claude { '/dew' }
    stub(Dude::Files).directory? { |path| !path.end_with?('note') }
    stub(Dude::Files).symlink? { |path| path.end_with?('link') }
    stub(Dude::Files).entries('/dew/jobs') { %w[a note link] }
    stub(Dude::Files).entries('/dew/dude/off') { %w[b] }
    stub(Dude::Files).entries('/fig') { %w[c] }
  end

  it('lists each folder to measure') { expect(folders.list).to eq(list) }

  context 'with no jobs' do
    before { stub(Dude::Files).entries('/dew/jobs') { [] } }

    it('lists the others') { expect(folders.list).to eq(list.drop(1)) }
  end
end
