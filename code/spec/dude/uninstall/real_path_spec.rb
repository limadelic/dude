require_relative '../../spec_helper'
require 'dude/uninstall/real_path'

module Dude
  class Uninstall
    describe RealPath do
      let(:real) { described_class }

      before do
        stub(files).realpath('/link') { '/real' }
        stub(files).realpath('/gone') { raise files.gone }
      end

      it 'of gives the real path' do
        expect(real.of('/link')).to eq '/real'
      end

      it 'of of a gone path is nil' do
        expect(real.of('/gone')).to be_nil
      end

      it 'folder gives the real path' do
        expect(real.folder('/link')).to eq '/real'
      end

      it 'folder of a gone path is the path' do
        expect(real.folder('/gone')).to eq '/gone'
      end
    end
  end
end
