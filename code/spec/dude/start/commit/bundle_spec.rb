require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/start/commit/bundle'

module Dude
  module Start
    module Commit
      describe Bundle, '#prefix' do
        let(:folder) { Object.new }
        let(:sut) { described_class.new }

        before do
          stub(Env).here { '/work' }
          mock(Pathname).new('/work') { folder }
        end

        def dir(found)
          gemfile = Object.new
          stub(Files).file?(gemfile) { found }
          dir = Object.new
          stub(dir).join('Gemfile') { gemfile }
          dir
        end

        context 'with a Gemfile here' do
          before { mock(folder).ascend { [dir(true)] } }

          it('bundle exec') { expect(sut.prefix).to eq %w[bundle exec] }
        end

        context 'with a Gemfile above' do
          before { mock(folder).ascend { [dir(false), dir(true)] } }

          it('prefixes bundle exec from a Gemfile above') do
            expect(sut.prefix).to eq %w[bundle exec]
          end
        end

        context 'with no Gemfile' do
          before { mock(folder).ascend { [dir(false), dir(false)] } }

          it('prefixes nothing') { expect(sut.prefix).to eq [] }
        end
      end
    end
  end
end
