import 'package:flutter_test/flutter_test.dart';
import 'package:pace/logic/category_guess.dart';
// the file being tested.

void main() {
  test('gym words give body', () {
    expect(guessCategory('Going to the GYM!'), 'body');
// expect(real answer, answer we want). if they are different, the test fails.
    expect(guessCategory('working out'), 'body');
    expect(guessCategory('I worked out'), 'body');
    expect(guessCategory('Running in the park'), 'body');
  });

  test('other categories', () {
    expect(guessCategory('Reply to one email'), 'messages');
    expect(guessCategory('Write my assignment'), 'study');
    expect(guessCategory('Study for exam'), 'study');
    expect(guessCategory('Do laundry'), 'chores');
  });

  test('not sure gives other', () {
    expect(guessCategory('run errands'), 'other');
// body and chores both get 1 point, so it is a tie.
    expect(guessCategory('Dinner and rest'), 'other');
    expect(guessCategory('brunch with Sam'), 'other');
// run is not matched inside brunch, because a word must start with it.
    expect(guessCategory(''), 'other');
  });
}
// end