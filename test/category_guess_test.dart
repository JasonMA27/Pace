import 'package:flutter_test/flutter_test.dart';
import 'package:pace/logic/category_guess.dart';
// the file we are testing.
import 'package:pace/logic/ladders.dart';
// textForLevel is tested here too.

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
    expect(guessCategory('Team meeting'), 'work');
    expect(guessCategory('Buy groceries'), 'errands');
    expect(guessCategory('Bake cookies'), 'cooking');
    expect(guessCategory('Take a nap'), 'selfcare');
    expect(guessCategory('Piano practice'), 'creative');
  });

  test('not sure gives other', () {
    expect(guessCategory('run errands'), 'other');
// body and errands both get 1 point, so it is a tie.
    expect(guessCategory('brunch with Sam'), 'other');
// run is not matched inside brunch, because a word must start with it.
    expect(guessCategory(''), 'other');
  });

  test('task name goes in the sentence', () {
    expect(textForLevel('Do laundry', 'chores', 0), 'Do laundry');
// level 0 shows the task as it is.
    expect(textForLevel('Do laundry', 'chores', 1), 'Just do laundry for 10 minutes');
    expect(textForLevel('Reply to Sam', 'messages', 3), 'Open the app');
// a sentence with no {task} stays the same.
    expect(textForLevel('GRE practice', 'creative', 1), 'Just GRE practice for 10 minutes');
// a short name in big letters stays big.
    expect(atLadderEnd('selfcare', 2), true);
// self-care has only 2 steps.
  });
}
// end