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
# Tests that the previous and next activity links say what they are and show the activity's icon.
#
# @package    theme_snap
# @copyright  2026 PickledKitty
# @license    http://www.gnu.org/copyleft/gpl.html GNU GPL v3 or later

@theme @theme_snap @theme_snap_ax
Feature: The previous and next activity links say they go to another activity or resource
  In order not to take them for paging within the activity
  As a student
  I need the links to say "Previous activity" or "Next resource" and so on, and show each one's icon

  Background:
    Given the following config values are set as admin:
      | enablecolourmodes | 1 | theme_boost |
    And the following "courses" exist:
      | fullname | shortname | category | format |
      | Course 1 | C1        | 0        | topics |
    And the following "users" exist:
      | username | firstname | lastname | email                |
      | student1 | Student   | One      | student1@example.com |
    And the following "course enrolments" exist:
      | user     | course | role    |
      | student1 | C1     | student |
    And the following "activities" exist:
      | activity | course | name         | idnumber | section |
      | assign   | C1     | Assignment 1 | assign1  | 1       |
      | forum    | C1     | Forum 1      | forum1   | 1       |
      | page     | C1     | Page 1       | page1    | 1       |

  @javascript @accessibility
  Scenario: Each link has a caption naming an activity or resource, its icon in its purpose colour, and a name that holds what it shows
    Given I am on the "Forum 1" "forum activity" page logged in as "student1"
    Then I should see "Previous activity" in the "#prev-activity-link" "css_element"
    And I should see "Assignment 1" in the "#prev-activity-link" "css_element"
    And "#prev-activity-link .activityiconcontainer.assessment img.activityicon[alt='']" "css_element" should exist
    And the "aria-label" attribute of "#prev-activity-link" "css_element" should contain "Previous activity: Assignment 1"
    And the "title" attribute of "#prev-activity-link" "css_element" should contain "Previous activity: Assignment 1"
    And I should see "Next resource" in the "#next-activity-link" "css_element"
    And I should see "Page 1" in the "#next-activity-link" "css_element"
    And "#next-activity-link .activityiconcontainer.content img.activityicon[alt='']" "css_element" should exist
    And the "aria-label" attribute of "#next-activity-link" "css_element" should contain "Next resource: Page 1"
    And the ".activity-navigation" "css_element" should meet accessibility standards
    When I click on "#next-activity-link" "css_element"
    Then "#next-activity-link" "css_element" should not exist
    And the "aria-label" attribute of "#prev-activity-link" "css_element" should contain "Previous activity: Forum 1"

  @javascript @accessibility
  Scenario Outline: The links share a narrow window and the bar meets accessibility standards in <mode> mode
    Given the following "user preferences" exist:
      | user     | preference             | value  |
      | student1 | theme_boost_colourmode | <mode> |
    And I change window size to "500x800"
    And I am on the "Forum 1" "forum activity" page logged in as "student1"
    Then "#prev-activity-link .activityiconcontainer" "css_element" should be visible
    And "#next-activity-link .activityiconcontainer" "css_element" should be visible
    And "#prev-activity-link" should end at least 16 pixels left of "#next-activity-link"
    And the ".activity-navigation" "css_element" should meet accessibility standards

    Examples:
      | mode  |
      | light |
      | dark  |

  @javascript @accessibility
  Scenario: On a narrow window a book shows the links, below its round previous and next chapter buttons
    Given the following "activities" exist:
      | activity | course | name   | idnumber | section |
      | book     | C1     | Book 1 | book1    | 1       |
    And the following "mod_book > chapters" exist:
      | book  | title          | content | pagenum | subchapter |
      | book1 | First chapter  | Lorem ipsum dolor sit amet, consectetur adipiscing elit. Sed do eiusmod tempor incididunt ut labore et dolore magna aliqua. Lorem ipsum dolor sit amet, consectetur adipiscing elit. Sed do eiusmod tempor incididunt ut labore et dolore magna aliqua. Lorem ipsum dolor sit amet, consectetur adipiscing elit. Sed do eiusmod tempor incididunt ut labore et dolore magna aliqua. Lorem ipsum dolor sit amet, consectetur adipiscing elit. Sed do eiusmod tempor incididunt ut labore et dolore magna aliqua. Lorem ipsum dolor sit amet, consectetur adipiscing elit. Sed do eiusmod tempor incididunt ut labore et dolore magna aliqua. Lorem ipsum dolor sit amet, consectetur adipiscing elit. Sed do eiusmod tempor incididunt ut labore et dolore magna aliqua. Lorem ipsum dolor sit amet, consectetur adipiscing elit. Sed do eiusmod tempor incididunt ut labore et dolore magna aliqua. Lorem ipsum dolor sit amet, consectetur adipiscing elit. Sed do eiusmod tempor incididunt ut labore et dolore magna aliqua. Lorem ipsum dolor sit amet, consectetur adipiscing elit. Sed do eiusmod tempor incididunt ut labore et dolore magna aliqua. Lorem ipsum dolor sit amet, consectetur adipiscing elit. Sed do eiusmod tempor incididunt ut labore et dolore magna aliqua. Lorem ipsum dolor sit amet, consectetur adipiscing elit. Sed do eiusmod tempor incididunt ut labore et dolore magna aliqua. Lorem ipsum dolor sit amet, consectetur adipiscing elit. Sed do eiusmod tempor incididunt ut labore et dolore magna aliqua. | 1       | 0          |
      | book1 | Second chapter | Second chapter content | 2       | 0          |
    And I change window size to "500x800"
    And I am on the "Book 1" "book activity" page logged in as "student1"
    # A chapter longer than the window, scrolled to the end, where the chapter buttons stop.
    When I scroll to the bottom
    Then "#prev-activity-link" "css_element" should be visible
    And I should see "Previous resource" in the "#prev-activity-link" "css_element"
    And the "aria-label" attribute of "#prev-activity-link" "css_element" should contain "Previous resource: Page 1"
    And the "width" style of "#mod_book-chaptersnavigation .btn-next" should be "45px"
    And "#mod_book-chaptersnavigation .btn-next" should be above ".activity-navigation"
    And the ".activity-navigation" "css_element" should meet accessibility standards
