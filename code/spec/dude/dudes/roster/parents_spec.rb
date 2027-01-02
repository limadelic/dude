require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dudes/roster/parents'
require_relative '../../../../lib/dude/dudes/roster/listener'

module Dude
  module Dudes
    describe Roster::Parents do
      let(:locals) { Object.new }
      let(:dew) { { 'otter ⑂ dew' => { 'parent' => 'otter' } } }
      let(:old) { dew }
      let(:new) { dew }
      let(:names) { ['otter ⑂ dew'] }
      let(:data) { { 'dudes' => old, 'doms' => {} } }
      let(:save) { Object.new }

      let(:trash) { Object.new }
      let(:trashed) { nil }

      before { stub(save).call { data['dudes'] = new } }
      before { stub(Roster::Parents::Rows).new { trash } }
      before { stub(trash).row { trashed } }

      after do
        described_class.new(locals).follow(data, 'dudes', names) { save.call }
      end

      context 'when a fork keeps its core' do
        it('regenerates it once') do
          mock(locals).new('otter', new).mock!.call
        end
      end

      context 'when a fork is added' do
        let(:old) { {} }

        it('regenerates its core') do
          mock(locals).new('otter', new).mock!.call
        end
      end

      context 'when a fork is renamed alone' do
        let(:new) { { 'wren ⑂ dew' => { 'parent' => 'otter' } } }

        it('regenerates its core') do
          mock(locals).new('otter', new).mock!.call
        end
      end

      context 'when a fork changes its core' do
        let(:new) { { 'wren ⑂ dew' => { 'parent' => 'wren' } } }
        let(:names) { ['otter ⑂ dew', 'wren ⑂ dew'] }

        before do
          mock(locals).new('otter', new) { mock!.call.subject }.ordered
        end

        it 'regenerates the old core, then the new one' do
          mock(locals).new('wren', new) { mock!.call.subject }.ordered
        end
      end

      context 'when the row has no core' do
        let(:old) { { 'oak' => { 'id' => 'o1' } } }
        let(:new) { old }
        let(:names) { ['oak'] }

        it('regenerates nothing') { dont_allow(locals).new }
      end

      context 'when no name is given' do
        let(:names) { [] }

        it('regenerates nothing') { dont_allow(locals).new }
      end

      context 'when the core of a fork is in the trash' do
        let(:trashed) { { 'id' => 'o1' } }
        let(:old) { { 'otter ⑂ kit' => { 'parent' => 'otter' } } }
        let(:new) { old }
        let(:names) { ['otter ⑂ kit'] }

        it('regenerates nothing') { dont_allow(locals).new }
      end

      context 'when a fork is made solo' do
        let(:fig) { { 'id' => 'f1', 'parent' => 'oak', 'fork' => 'fig' } }
        let(:oak) { { 'id' => 'o1' } }
        let(:solo) { { 'id' => 'f1', 'type' => 'solo', 'home' => '/new' } }
        let(:old) { { 'fig' => fig, 'oak' => oak } }
        let(:new) { { 'fig' => solo, 'oak' => oak } }
        let(:names) { ['fig'] }

        before { mock(save).call.ordered { data['dudes'] = new } }

        it 'regenerates the old parent core after the save' do
          mock(locals).new('oak', new) { mock!.call.subject }.ordered
        end
      end
    end

    describe Roster::Parents, 'by default' do
      before { mock(Roster::Listener).for(:forks) { Object.new } }

      it('asks the listener for forks') { described_class.new }
    end
  end
end
