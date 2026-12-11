# frozen_string_literal: true

# Filter class to remove members of a particular Entitlements-managed group.

module Entitlements
  class Data
    class Groups
      class Calculated
        class Filters
          class MemberOfGroup < Entitlements::Data::Groups::Calculated::Filters::Base
            include ::Contracts::Core
            C = ::Contracts

            # Determine if the member is filtered as per this definition. Return true if the member
            # is to be filtered out, false if the member does not match the filter.
            #
            # member - Entitlements::Models::Person object
            #
            # Returns true if the person is to be filtered out, false otherwise.
            Contract Entitlements::Models::Person => C::Bool
            def filtered?(member)
              return false if filter == :all
              return false unless member_of_named_group?(member, config.fetch("group"))
              return true if filter == :none
              !member_of_filter?(member)
            end

            # Remove from a set, in place, every member that `filtered?` would return true for. Gives the
            # same answer as calling `filtered?` on each member, but is much faster for large sets.
            #
            # members - Set of Entitlements::Models::Person objects (modified in place)
            #
            # Returns the same Set.
            Contract C::SetOf[Entitlements::Models::Person] => C::SetOf[Entitlements::Models::Person]
            def reject_filtered!(members)
              return members if filter == :all || members.empty?
              reject_gated_members!(members, named_group_uids(config.fetch("group")))
            end
          end
        end
      end
    end
  end
end
