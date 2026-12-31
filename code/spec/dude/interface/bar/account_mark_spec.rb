require_relative '../../../spec_helper'
require 'dude/interface/bar/account_mark'

module Dude
  module Interface
    describe Bar::AccountMark do
      let(:show) { Object.new }
      let(:account) { Object.new }
      let(:email) { 'ham@x.test' }
      let(:sut) { described_class.new(show, account: account) }

      before do
        stub(account).email { email }
        stub(show).run(['account']) { :shown }
        stub(Bar::AccountMarks).set(email, '🐹') { :set }
      end

      it('sets the mark') { expect(sut.set('🐹')).to eq :shown }

      context 'with no account logged in' do
        let(:email) { nil }

        it('says no account is logged in') do
          expect_abort('no account is logged in') { sut.set('🐹') }
        end
      end
    end
  end
end
