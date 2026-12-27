require_relative '../../spec_helper'
require 'dude/settings/swap'

describe Dude::Settings::Swap do
  include RR::DSL

  let(:sut) { described_class.new(dirs: dirs, temp: temp, files: files) }
  let(:dirs) { Object.new }
  let(:temp) { Object.new }
  let(:files) { Object.new }
  let(:file) { Object.new }

  context 'with the folder and the temp file' do
    before do
      mock(dirs).mkdir_p('/h').ordered
      mock(temp).create(%w[.settings .tmp], '/h').yields(file).ordered
      stub(file).path { '/h/temp' }
      stub(file).chmod
      stub(file).binmode
      stub(file).write
      stub(file).close
      stub(files).rename
    end

    it('makes the folder first') { sut.write('/h/a.json', '{}', 0o600) }
  end

  context 'with the body staged and renamed' do
    before do
      stub(dirs).mkdir_p
      stub(temp).create(%w[.settings .tmp], '/h').yields(file)
      stub(file).path { '/h/temp' }
      mock(file).chmod(0o600).ordered
      mock(file).binmode.ordered
      mock(file).write('{}').ordered
      mock(file).close.ordered
      mock(files).rename('/h/temp', '/h/a.json').ordered
    end

    it('stages, then renames') { sut.write('/h/a.json', '{}', 0o600) }
  end
end
