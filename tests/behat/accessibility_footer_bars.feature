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
# Tests that the bars pinned to the bottom of the window are in the brand colour, with controls that read on it.
#
# @package    theme_snap
# @copyright  2026 PickledKitty
# @license    http://www.gnu.org/copyleft/gpl.html GNU GPL v3 or later

@theme @theme_snap @theme_snap_ax
Feature: The bars pinned to the bottom of the window stand out in the brand colour
  In order to tell the bars at the bottom of the window from the page
  As a user
  I need them in the brand colour, with text and buttons I can read on it, in light and dark mode

  Background:
    Given the following config values are set as admin:
      | enablecolourmodes | 1 | theme_boost |
    And the following "courses" exist:
      | fullname | shortname | category | format |
      | Course 1 | C1        | 0        | topics |
    And the following "users" exist:
      | username | firstname | lastname | email                |
      | teacher1 | Teacher   | One      | teacher1@example.com |
    And the following "course enrolments" exist:
      | user     | course | role           |
      | teacher1 | C1     | editingteacher |
    And the following "activities" exist:
      | activity | course | name         | idnumber | section |
      | assign   | C1     | Assignment 1 | assign1  | 1       |
      | page     | C1     | Page 1       | page1    | 1       |
      | book     | C1     | Book 1       | book1    | 1       |
    And the following "mod_book > chapters" exist:
      | book  | title       | content           | pagenum | subchapter |
      | book1 | Chapter one | A short chapter.  | 1       | 0          |

  @javascript @accessibility
  Scenario Outline: The previous and next activity bar is in the brand colour, with white links, in <mode> mode
    Given the following "user preferences" exist:
      | user     | preference             | value  |
      | teacher1 | theme_boost_colourmode | <mode> |
    And I change window size to "large"
    And I am on the "Assignment 1" "assign activity" page logged in as "teacher1"
    Then the "background-color" style of ".activity-navigation" should be "rgb(130, 0, 158)"
    And the "color" style of "#next-activity-link" should be "rgb(255, 255, 255)"
    And the "color" style of "#next-activity-link .snap-activity-nav-caption" should be "rgb(255, 255, 255)"
    # No strip of page between the bar and the page footer.
    And the "margin-top" style of "#moodle-footer" should be "0px"
    And the ".activity-navigation" "css_element" should meet accessibility standards

    Examples:
      | mode  |
      | light |
      | dark  |

  @javascript @accessibility
  Scenario Outline: A form's Save bar is in the brand colour, with white buttons and brand text, in <mode> mode
    Given the following "user preferences" exist:
      | user     | preference             | value  |
      | teacher1 | theme_boost_colourmode | <mode> |
    And I change window size to "large"
    And I am on the "Assignment 1" "assign activity editing" page logged in as "teacher1"
    Then the "background-color" style of "#sticky-footer" should be "rgb(130, 0, 158)"
    And the "background-color" style of "#sticky-footer .btn-primary" should be "rgb(255, 255, 255)"
    And the "color" style of "#sticky-footer .btn-primary" should be "rgb(130, 0, 158)"
    And the "color" style of "#sticky-footer .btn-secondary" should be "rgb(255, 255, 255)"
    And the "sticky-footer" "region" should meet accessibility standards
    When I set the focus on the "#id_submitbutton2" "css_element"
    And I press the tab key
    Then the focused element is "#id_submitbutton" "css_element"
    And the "outline-style" style of "#id_submitbutton" should be "solid"
    And the "outline-color" style of "#id_submitbutton" should be "rgb(255, 255, 255)"

    Examples:
      | mode  |
      | light |
      | dark  |

  @javascript @accessibility
  Scenario: On a narrow window the previous and next activity links are still a band in the brand colour, not pinned
    Given I change window size to "500x800"
    And I am on the "Assignment 1" "assign activity" page logged in as "teacher1"
    Then "#next-activity-link" "css_element" should be visible
    And the "background-color" style of ".activity-navigation" should be "rgb(130, 0, 158)"
    And the "position" style of ".activity-navigation" should be "static"
    And the "color" style of "#next-activity-link" should be "rgb(255, 255, 255)"
    And the "margin-top" style of "#moodle-footer" should be "0px"
    And the ".activity-navigation" "css_element" should meet accessibility standards

  # The sidebar strip's round Menu button stands out over the right end of the bars. 13px: a keyboard focus ring 5px
  # out from the control, then at least 8px before the button.
  @javascript
  Scenario Outline: The previous and next activity bar's last link stops short of the sidebar's round button at <size>
    Given I change window size to "<size>"
    And I am on the "Assignment 1" "assign activity" page logged in as "teacher1"
    Then "#next-activity-link" should end at least 13 pixels left of ".snap-sidebar-menu-trigger"

    Examples:
      | size    |
      | large   |
      | 500x800 |

  @javascript
  Scenario Outline: An admin settings page's Save changes button stops short of the sidebar's round button at <size>
    Given I change window size to "<size>"
    And I log in as "admin"
    And I visit "/admin/settings.php?section=loginsettings"
    Then "#sticky-footer button[type='submit']" should end at least 13 pixels left of ".snap-sidebar-menu-trigger"

    Examples:
      | size    |
      | large   |
      | 500x800 |

  # A short page in a tall window: the page footer follows the bar and fills the rest of the window, with no gap
  # between them. The book's contents beside the chapter keep some room above the bar.
  @javascript @accessibility
  Scenario: On a short activity page the bar sits straight on the page footer, with room above it
    Given I change window size to "1400x1600"
    And I am on the "Book 1" "book activity" page logged in as "teacher1"
    Then "#snap-inline-fake-blocks .block" "css_element" should be visible
    And there should be at most 1 pixels between the bottom of ".activity-navigation" and the top of "#moodle-footer"
    And there should be at least 24 pixels between the bottom of "#snap-inline-fake-blocks" and the top of ".activity-navigation"
    And the "body" "css_element" should meet accessibility standards

  # The book's contents stay in view beside the chapter as you scroll, but stop above the bar rather than sliding
  # over it at the end of the page.
  @javascript @accessibility
  Scenario: Scrolled to the end of a book in a short window, the book's contents stop above the bar
    Given I change window size to "1400x500"
    And I am on the "Book 1" "book activity" page logged in as "teacher1"
    And "#snap-inline-fake-blocks .block" "css_element" should be visible
    When I scroll to the bottom
    Then there should be at least 24 pixels between the bottom of "#snap-inline-fake-blocks" and the top of ".activity-navigation"
    And the "body" "css_element" should meet accessibility standards
