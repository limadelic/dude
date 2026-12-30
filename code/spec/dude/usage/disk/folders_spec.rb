require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/usage/disk/folders'

module Dude
  module Usage
    module Disk
      describe Folders do
        let(:folders) { described_class.new('/fig') }
        let(:list) { %w[/dew/jobs/a /dew/dude/off/b /fig/c /dew/projects] }

        before do
          stub(Env).claude { '/dew' }
          stub(Files).directory? { |path| !path.end_with?('note') }
          stub(Files).symlink? { |path| path.end_with?('link') }
          stub(Files).entries('/dew/jobs') { %w[a note link] }
          stub(Files).entries('/dew/dude/off') { %w[b] }
          stub(Files).entries('/fig') { %w[c] }
        end

        it('lists each folder to measure') { expect(folders.list).to eq(list) }

        context 'with no jobs' do
          before { stub(Files).entries('/dew/jobs') { [] } }

          it('lists the others') { expect(folders.list).to eq(list.drop(1)) }
        end
      end
    end
  end
end
