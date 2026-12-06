import { ComponentFixture, TestBed, waitForAsync } from '@angular/core/testing';

import { FeedComponent } from './feed.component';
import {provideHttpClientTesting} from "@angular/common/http/testing";
import {provideHttpClient} from "@angular/common/http";
import {provideAnimations} from "@angular/platform-browser/animations";
import {MoodleStringPipe} from "../moodle-string.pipe";
import {StringService} from "../string.service";
import {MockStringService} from "../string.service.spec";

describe('FeedComponent', () => {
  let component: FeedComponent;
  let fixture: ComponentFixture<FeedComponent>;

  beforeEach(waitForAsync(() => {
    TestBed.configureTestingModule({
      declarations: [ FeedComponent ],
      imports: [MoodleStringPipe],
      providers: [
        provideAnimations(),
        provideHttpClient(),
        provideHttpClientTesting(),
        {
          provide: StringService,
          useClass: MockStringService
        }
      ],
    })
    .compileComponents();
  }));

  beforeEach(() => {
    fixture = TestBed.createComponent(FeedComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });

  // Items as the feed web service gives them; only the count matters here.
  const items = (count: number) => Array.from({length: count}, (_, i) => ({itemId: i + 1} as any));

  describe('View more', () => {
    beforeEach(() => {
      component.pageSize = 3;
      component.nextPage = 0;
      component.feedItems = [];
      component.resetInProgress = false;
    });

    it('is not offered for a server page of exactly 3', () => {
      component.processNextPage(items(3));
      expect(component.feedItems.length).toBe(3);
      expect(component.nextPage).toBe(-1);
    });

    it('is offered when the server sends one more than a page, which is left out', () => {
      component.processNextPage(items(4));
      expect(component.feedItems.length).toBe(3);
      expect(component.nextPage).toBe(1);
    });

    it('is not offered when the list fetched for virtual paging has exactly a page', () => {
      component.virtualPaging = true;
      (component as any).feedItemCache = items(3); // Private: the list fetched in one go.
      component.nextPage = 1;
      component.processVirtualPaging();
      expect(component.feedItems.length).toBe(3);
      expect(component.nextPage).toBe(-1);
    });

    it('is offered while the list fetched for virtual paging has items left', () => {
      component.virtualPaging = true;
      (component as any).feedItemCache = items(5); // Private: the list fetched in one go.
      component.nextPage = 1;
      component.processVirtualPaging();
      expect(component.feedItems.length).toBe(3);
      expect(component.nextPage).toBe(2);
      component.processVirtualPaging();
      expect(component.feedItems.length).toBe(5);
      expect(component.nextPage).toBe(-1);
    });
  });
});
