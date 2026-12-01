// Command aocinput fetches (or reads from cache) one day's puzzle input and
// prints the absolute path of the cached file. It exists so non-Go solutions
// (the year2026 Gleam project) share the Go harness's cookie, cache, and
// User-Agent handling instead of reimplementing them.
//
// Paths in package aoc are relative to a directory one level below the repo
// root (that's where `go test ./yearNNNN` runs), so run this from a year
// directory:
//
//	cd year2026 && go run ../cmd/aocinput 2026 1
package main

import (
	"fmt"
	"os"
	"path/filepath"
	"strconv"

	"github.com/phinze/adventofcode/aoc"
)

func main() {
	if len(os.Args) != 3 {
		fmt.Fprintln(os.Stderr, "usage: aocinput YEAR DAY")
		os.Exit(2)
	}
	year, err := strconv.Atoi(os.Args[1])
	if err != nil {
		fmt.Fprintf(os.Stderr, "bad year %q\n", os.Args[1])
		os.Exit(2)
	}
	day, err := strconv.Atoi(os.Args[2])
	if err != nil {
		fmt.Fprintf(os.Stderr, "bad day %q\n", os.Args[2])
		os.Exit(2)
	}

	if _, err := aoc.FetchInput(year, day); err != nil {
		fmt.Fprintf(os.Stderr, "fetching %d day %d: %s\n", year, day, err)
		os.Exit(1)
	}
	path, err := filepath.Abs(aoc.CachePath(year, day))
	if err != nil {
		fmt.Fprintln(os.Stderr, err)
		os.Exit(1)
	}
	fmt.Println(path)
}
