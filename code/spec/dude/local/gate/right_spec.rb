require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/local/gate/right'
require_relative '../../../../lib/dude/local/caller_local'

module Dude
  module Local
    module Gate
      describe Right do
        def right(owner, name)
          own = Object.new
          stub(own).name { owner }
          stub(own).path { '/fig/CLAUDE.local.md' }
          described_class.new(own, name)
        end

        it 'refuses another dude than the caller' do
          expect(right('lark', 'heron').refused?).to be true
        end

        it 'allows the caller itself' do
          expect(right('lark', 'lark').refused?).to be false
        end

        it 'allows a plain shell with no caller name' do
          expect(right(nil, 'heron').refused?).to be_falsey
        end

        it 'says which local the caller may write' do
          expect(right('lark', 'heron').reason).to include('your own local')
        end
      end
    end
  end
end
