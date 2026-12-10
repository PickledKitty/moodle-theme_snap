# This file is part of Moodle - http://moodle.org/
#
# Moodle is free software: you can redistribute it and/or modify
# it under the terms of the GNU General Public License as published by
# the Free Software Foundation, either version 3 of the License, or
# (at your option) any later version.
#
# Moodle is distributed in the hope that it will be useful,
# but WITHOUT ANY WARRANTY; without even the implied warranty of
# MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
# GNU General Public License for more details.
#
# You should have received a copy of the GNU General Public License
# along with Moodle.  If not, see <http://www.gnu.org/licenses/>.
#
# Tests for the tabs on Snap's settings page: a row with More on narrow screens, a list down the left on wide ones.
#
# @package    theme_snap
# @copyright  2026 PickledKitty
# @license    http://www.gnu.org/copyleft/gpl.html GNU GPL v3 or later

@theme @theme_snap @theme_snap_ax
Feature: Snap's settings tabs fit narrow screens
  In order to move between Snap's settings on a phone without scrolling past a long list
  As an admin
  I need the settings tabs in one row, with the rest under More, and the current one marked

  @javascript @accessibility
  Scenario: On a narrow screen the tabs are a row, the rest under More
    Given I change window size to "640x900"
    And I log in as "admin"
    And I visit "/admin/settings.php?section=themesettingsnap"
    Then "#snap-admin-tabs-more" "css_element" should be visible
    And "Basics" "link" should be visible
    And "Snap footer" "link" should not be visible
    And the "#snap-admin-tabs" "css_element" should meet accessibility standards
    # Choosing a tab under More: More shows as the current tab, and focus goes back to it.
    When I click on "#snap-admin-tabs-more" "css_element"
    And I click on "Snap footer" "link" in the "#snap-admin-tabs .dropdown-menu" "css_element"
    Then "#snapfootersettings" "css_element" should be visible
    And the "class" attribute of "#snap-admin-tabs-more" "css_element" should contain "active"
    And the "aria-current" attribute of "#snap-admin-tab-snapfootersettings" "css_element" should contain "true"
    And the focused element is "#snap-admin-tabs-more" "css_element"
    # Escape closes More and leaves focus on it.
    When I click on "#snap-admin-tabs-more" "css_element"
    And I press the escape key
    Then the "aria-expanded" attribute of "#snap-admin-tabs-more" "css_element" should contain "false"
    And the focused element is "#snap-admin-tabs-more" "css_element"
    # The open tab is kept when the page reloads, as after Save changes.
    When I reload the page
    Then "#snapfootersettings" "css_element" should be visible
    And the "class" attribute of "#snap-admin-tabs-more" "css_element" should contain "active"

  @javascript @accessibility
  Scenario: On a wide screen the tabs are a list down the left
    Given I change window size to "large"
    And I log in as "admin"
    And I visit "/admin/settings.php?section=themesettingsnap"
    Then "#snap-admin-tabs-more" "css_element" should not be visible
    And "Snap footer" "link" should be visible
    And the "aria-orientation" attribute of "#snap-admin-tabs" "css_element" should contain "vertical"
    And "#snap-admin-tab-themesnapbranding" should be above "#snap-admin-tab-themesnapcoverdisplay"
    And the "#snap-admin-tabs" "css_element" should meet accessibility standards
