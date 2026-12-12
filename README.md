# Advent of Code 2026 in nim

[![.github/workflows/tests.yaml](https://github.com/Niphram/aoc2026/actions/workflows/tests.yaml/badge.svg)](https://github.com/Niphram/aoc2026/actions/workflows/tests.yaml)

Doing nim this year

## Conclusion

I'll be honest: I'm probably not going to use nim again. 
Some of the reasons are definetly subjective (I personally hate whitespace scoping), but there are definetly things I'd argue are more general problems:

It has some cool ideas. Macros and templates are a cool way to extend the language, although I haven't written any for this challenge.
In my opinion the standard library could use some improvement. Some things aren't there that I would expect, like finding the minimum in an array using a specific compare function. Or better support suport for iterators (the manual talks about how great the lazily evaluated iterators are, but I could not find a way to do things like mapping of values). Or maybe these things do exist, but I was to dumb to find them - which brings me to the next point.

Docs could also use some improvement. I was used to it by the end and could find my way around, but just answering a question like "what are the procedures concerning sequences in the standard library" wasn't easy.

Also, the tooling is... not great. Maybe my setup is broken, but the LSP crashing whenever I'm adding an import just one of the things that regularly happened.
Pressing the "Restart Nimsuggest" action is basically in my muscle memory now.
Compiler errors can also be a pain to understand, especially when using generics. But to be fair, thats the case for lots of languages.

Maybe I'll revisit nim in the future, but as it stands I don't have many reasons to choose it over other languages like Zig or Odin.