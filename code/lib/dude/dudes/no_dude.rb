require_relative '../refusal'

module Dude
  module Dudes
    class NoDude < Refusal
      def self.named(name, registry)
        return unknown(name) unless gone?(name, registry)

        Refusal.new(text(name, registry))
      end

      def self.unknown(name)
        new("no dude named #{name}")
      end

      def self.text(name, registry)
        dom = dom_of(name, registry)
        return back(name, "dude dom #{dom} -rm") if dom_gone?(registry, dom)

        back(name, "dude #{name} on")
      end

      def self.stray(name, registry)
        return named(name, registry) if gone?(name, registry)

        new(fresh(name))
      end

      def self.fresh(name)
        "no dude named #{name}, type: dude new #{name}, " \
          'or dude help for the commands'
      end

      def self.gone?(name, registry)
        registry.removed_rows.key?(name) || registry.trashed_rows.key?(name)
      end

      def self.dom_of(name, registry)
        registry.trashed_rows.dig(name, 'dom') || registry.parentage.dom(name)
      end

      def self.back(name, cmd)
        "#{name} is removed, bring it back with: #{cmd}"
      end

      def self.dom_gone?(registry, dom)
        registry.all_doms.dig(dom, 'removed')
      end

      private_class_method :text, :back, :dom_gone?, :fresh
    end
  end
end
