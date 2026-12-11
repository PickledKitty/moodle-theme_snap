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
# Tests that a book's previous and next chapter buttons don't cover the chapter on narrow screens.
#
# @package    theme_snap
# @copyright  2026 PickledKitty
# @license    http://www.gnu.org/copyleft/gpl.html GNU GPL v3 or later

@theme @theme_snap @theme_snap_ax
Feature: A book's previous and next chapter buttons come after the chapter on narrow screens
  In order to read all of a chapter on a phone
  As a student
  I need the previous and next chapter buttons after the chapter, not pinned over its text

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
      | activity | course | name   | idnumber | section |
      | book     | C1     | Book 1 | book1    | 1       |
    And the following "mod_book > chapters" exist:
      | book  | title          | content                | pagenum | subchapter |
      | book1 | First chapter  | First chapter content  | 1       | 0          |
      | book1 | Second chapter | Second chapter content | 2       | 0          |
      | book1 | Third chapter  | Third chapter content  | 3       | 0          |

  @javascript @accessibility
  Scenario Outline: On a narrow window the buttons follow the chapter text, in <mode> mode
    Given the following "user preferences" exist:
      | user     | preference             | value  |
      | student1 | theme_boost_colourmode | <mode> |
    And I change window size to "500x800"
    And I am on the "Book 1" "book activity" page logged in as "student1"
    And I click on ".snap-book-chapternav-end .btn-next" "css_element"
    Then I should see "Second chapter content"
    And "#mod_book-chaptersnavigation .btn-next" "css_element" should not be visible
    And ".snap-book-chapternav-end .btn-previous" "css_element" should be visible
    And ".snap-book-chapternav-end .btn-next" "css_element" should be visible
    And "#mod_book-chapter" should be above ".snap-book-chapternav-end"
    And the "aria-label" attribute of ".snap-book-chapternav-end .btn-next" "css_element" should contain "Next: Third chapter"
    And the ".snap-book-chapternav-end" "css_element" should meet accessibility standards
    When I click on ".snap-book-chapternav-end .btn-next" "css_element"
    Then I should see "Third chapter content"

    Examples:
      | mode  |
      | light |
      | dark  |

  @javascript
  Scenario: On a wide window the book keeps Moodle's buttons beside the chapter
    Given I change window size to "large"
    And I am on the "Book 1" "book activity" page logged in as "student1"
    Then "#mod_book-chaptersnavigation .btn-next" "css_element" should be visible
    And ".snap-book-chapternav-end" "css_element" should not be visible
