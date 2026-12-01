package aoc

import (
	"errors"
	"fmt"
	"io"
	"net/http"
	"os"
	"path/filepath"
	"strconv"
	"strings"
)

const cacheDir = "../.aoc-input-cache"
const sessionPath = "../session.cookie"
const inputUrl = "https://adventofcode.com/%d/day/%d/input"
const userAgent = "phinze-aoc-fetcher/dev https://github.com/phinze/adventofcode/blob/main/aoc/aoc.go"

func CachePath(year, day int) string {
	return filepath.Join(cacheDir, strconv.Itoa(year), strconv.Itoa(day))
}

func IsCached(year, day int) bool {
	_, err := os.Stat(CachePath(year, day))
	return !errors.Is(err, os.ErrNotExist)
}

func CacheWrite(year, day int, result string) error {
	path := CachePath(year, day)

	if err := os.MkdirAll(filepath.Dir(path), 0755); err != nil {
		return err
	}

	return os.WriteFile(path, []byte(result), 0644)
}

func CacheRead(year, day int) (string, error) {
	data, err := os.ReadFile(CachePath(year, day))
	if err != nil {
		return "", err
	}
	return string(data), nil
}

func ReadThroughCache(year, day int, fetch func() (string, error)) (string, error) {
	result, err := fetch()
	if err != nil {
		return "", err
	}
	if err := CacheWrite(year, day, result); err != nil {
		return "", err
	}
	return result, nil
}

func FetchInput(year int, day int) (string, error) {
	if IsCached(year, day) {
		return CacheRead(year, day)
	} else {
		return ReadThroughCache(year, day, func() (string, error) {
			return GetInputFromServer(year, day)
		})
	}
}

func GetInputFromServer(year int, day int) (string, error) {
	url := fmt.Sprintf(inputUrl, year, day)

	// Need manually arranged session cookie grabbed from browser
	session, err := os.ReadFile(sessionPath)
	if err != nil {
		return "", err
	}

	req, err := http.NewRequest(http.MethodGet, url, nil)
	if err != nil {
		return "", err
	}
	// Setting user agent as requested here:
	//   https://reddit.com/r/adventofcode/comments/z9dhtd/please_include_your_contact_info_in_the_useragent/
	req.Header.Set("User-Agent", userAgent)
	req.AddCookie(&http.Cookie{
		Name:  "session",
		Value: strings.TrimSpace(string(session)),
	})

	resp, err := http.DefaultClient.Do(req)
	if err != nil {
		return "", err
	}
	defer resp.Body.Close()

	body, err := io.ReadAll(resp.Body)
	if err != nil {
		return "", err
	}
	// Don't let an error page (puzzle not unlocked yet, expired cookie) land
	// in the cache masquerading as input.
	if resp.StatusCode != http.StatusOK {
		return "", fmt.Errorf("fetching %s: %s: %s", url, resp.Status, strings.TrimSpace(string(body)))
	}

	return string(body), nil
}
