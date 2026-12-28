require_relative '../../../../lib/dude/env'
require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dudes/resume/disk'

module Dude
  module Dudes
    module Resume
      describe Disk do
        let(:sut) { described_class.new }
        let(:file) { File.expand_path(__FILE__) }
        let(:folder) { File.dirname(file) }
        let(:pattern) { "#{folder}/disk_*" }

        it('says a file is a file') { expect(sut.file?(file)).to be(true) }

        it('says a folder is not a file') do
          expect(sut.file?(folder)).to be(false)
        end

        it('lists the matching files') do
          expect(sut.glob(pattern)).to eq([file])
        end

        context 'when the file has a text' do
          before { stub(files).read(file) { 'text' } }

          it('reads the text of a file') do
            expect(sut.read(file)).to eq('text')
          end
        end

        context 'when the file has a time' do
          before { stub(files).mtime(file) { Time.at(7) } }

          it('gives its mtime') { expect(sut.mtime(file)).to eq(Time.at(7)) }
        end
      end
    end
  end
end
