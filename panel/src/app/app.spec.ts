import { TestBed } from '@angular/core/testing';
import { provideRouter } from '@angular/router';
import { panelTestProviders } from '../testing/panel-testing';
import { App } from './app';

describe('App', () => {
  beforeEach(async () => {
    await TestBed.configureTestingModule({
      imports: [App],
      providers: [provideRouter([]), ...panelTestProviders()],
    }).compileComponents();
  });

  it('creates the standalone application root', () => {
    const fixture = TestBed.createComponent(App);
    expect(fixture.componentInstance).toBeTruthy();
  });
});
