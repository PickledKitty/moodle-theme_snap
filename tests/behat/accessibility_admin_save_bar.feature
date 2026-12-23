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
# Tests that long admin settings forms have their Save button in the bar pinned to the bottom of the window.
#
# @package    theme_snap
# @copyright  2026 PickledKitty
# @license    http://www.gnu.org/copyleft/gpl.html GNU GPL v3 or later

@theme @theme_snap @theme_snap_ax
Feature: Admin settings pages save from a bar at the bottom of the window
  In order to save a long page of settings without scrolling to its end
  As an admin
  I need the Save changes button in the bar pinned to the bottom of the window

  @javascript @accessibility
  Scenario Outline: The <page> page's Save changes button is in the bar, and saves
    Given I log in as "admin"
    And I visit "<url>"
    Then "#adminsettings #sticky-footer button[type='submit'], #adminsettings #sticky-footer input[type='submit']" "css_element" should exist
    And the "background-color" style of "#sticky-footer" should be "rgb(130, 0, 158)"
    And the "sticky-footer" "region" should meet accessibility standards
    When I set the field "<field>" to "https://example.com/reset"
    And I click on "Save changes" "button" in the "sticky-footer" "region"
    Then I should see "Changes saved"
    And the field "<field>" matches value "https://example.com/reset"

    Examples:
      | page           | url                                          | field                  |
      | settings       | /admin/settings.php?section=loginsettings    | Forgotten password URL |
      | search results | /admin/search.php?query=forgottenpasswordurl | Forgotten password URL |
      | category       | /admin/category.php?category=login           | Forgotten password URL |
