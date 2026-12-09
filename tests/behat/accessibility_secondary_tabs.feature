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
# Tests for the secondary navigation (Course, Settings, Participants...) as tabs, once Moodle's React bar has loaded.
#
# @package    theme_snap
# @copyright  2026 PickledKitty
# @license    http://www.gnu.org/copyleft/gpl.html GNU GPL v3 or later

@theme @theme_snap @theme_snap_ax
Feature: The secondary navigation shows as tabs
  In order to see which of the course's pages I'm on
  As a teacher
  I need the secondary navigation to show its links as tabs with the current one marked

  Background:
    Given the following "courses" exist:
      | fullname | shortname | category |
      | Course 1 | C1        | 0        |
    And the following "users" exist:
      | username | firstname | lastname | email                |
      | teacher1 | Teacher   | One      | teacher1@example.com |
    And the following "course enrolments" exist:
      | user     | course | role           |
      | teacher1 | C1     | editingteacher |
    And I am on the "C1" "enrolled users" page logged in as "teacher1"

  @javascript @accessibility
  Scenario: The current page's tab is boxed, on the page's background, with the other tabs as links
    Then ".secondary-navigation .secondarynav-tabbar.secondarynav-measured" "css_element" should be visible
    And I should see "Participants" in the ".secondary-navigation .mds-nav-pill--selected" "css_element"
    And the "aria-current" attribute of ".secondary-navigation .mds-nav-pill--selected" "css_element" should contain "page"
    And the "border-top-color" style of ".secondary-navigation .mds-nav-pill--selected" should be "rgba(0, 0, 0, 0.45)"
    And the "border-left-color" style of ".secondary-navigation .mds-nav-pill--selected" should be "rgba(0, 0, 0, 0.45)"
    And the "background-color" style of ".secondary-navigation .mds-nav-pill--selected" should be "rgb(255, 255, 255)"
    And the "border-top-color" style of ".secondary-navigation .mds-nav-pill:not(.mds-nav-pill--selected)" should be "rgba(255, 255, 255, 0)"
    And the "background-color" style of ".secondary-navigation .mds-nav-pill:not(.mds-nav-pill--selected)" should be "rgba(255, 255, 255, 0)"
    And ".secondary-navigation .mds-nav-pill__indicator" "css_element" should not be visible
    And the "border-bottom-color" style of ".secondary-navigation .more-nav" should be "rgba(0, 0, 0, 0.45)"
    And ".secondary-navigation .snap-secondary-navigation-icon[aria-hidden='true']" "css_element" should exist
    And the ".secondary-navigation" "css_element" should meet accessibility standards

  @javascript
  Scenario: The tabs are reached with the arrow keys, and More opens and closes from the keyboard
    Given I change window size to "large"
    When I set the focus on the ".secondary-navigation .mds-nav-pill--selected" "css_element"
    And I press the right key
    Then the focused element is "Grades" "link" in the ".secondary-navigation" "css_element"
    When I press the end key
    And I press the enter key
    Then ".secondary-navigation .dropdown-menu.show" "css_element" should be visible
    When I press the escape key
    Then ".secondary-navigation .dropdown-menu.show" "css_element" should not exist
    And the focused element is ".secondary-navigation .dropdown-toggle" "css_element"
