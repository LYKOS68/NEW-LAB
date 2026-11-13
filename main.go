package main

import (
	"bufio"
	"encoding/json"
	"errors"
	"io/fs"
	"log"
	"net/http"
	"os"
	"strings"
	"sync"
)

const datei = "anzeigen.jsonl"

type anzeige struct {
	Text string `json:"text"`
}

var mu sync.Mutex // schuetzt datei

func posten(w http.ResponseWriter, r *http.Request) {
	var a anzeige
	if err := json.NewDecoder(http.MaxBytesReader(w, r.Body, 16<<10)).Decode(&a); err != nil {
		http.Error(w, "ungueltiges JSON", http.StatusBadRequest)
		return
	}
	if strings.TrimSpace(a.Text) == "" {
		http.Error(w, "text fehlt", http.StatusBadRequest)
		return
	}
	zeile, err := json.Marshal(a)
	if err != nil {
		http.Error(w, err.Error(), http.StatusInternalServerError)
		return
	}

	mu.Lock()
	defer mu.Unlock()
	f, err := os.OpenFile(datei, os.O_APPEND|os.O_CREATE|os.O_WRONLY, 0o644)
	if err != nil {
		http.Error(w, err.Error(), http.StatusInternalServerError)
		return
	}
	_, err = f.Write(append(zeile, '\n'))
	if cerr := f.Close(); err == nil {
		err = cerr
	}
	if err != nil {
		http.Error(w, err.Error(), http.StatusInternalServerError)
		return
	}
	w.WriteHeader(http.StatusCreated)
}

func feed(w http.ResponseWriter, r *http.Request) {
	liste := []anzeige{}

	mu.Lock()
	f, err := os.Open(datei)
	if errors.Is(err, fs.ErrNotExist) {
		err = nil // noch keine Anzeige: leerer Feed
	} else if err != nil {
		mu.Unlock()
		http.Error(w, err.Error(), http.StatusInternalServerError)
		return
	} else {
		s := bufio.NewScanner(f)
		for s.Scan() {
			var a anzeige
			if err = json.Unmarshal(s.Bytes(), &a); err != nil {
				break
			}
			liste = append(liste, a)
		}
		if err == nil {
			err = s.Err()
		}
		f.Close()
	}
	mu.Unlock()
	if err != nil {
		http.Error(w, "anzeigen.jsonl defekt: "+err.Error(), http.StatusInternalServerError)
		return
	}

	w.Header().Set("Content-Type", "application/json")
	json.NewEncoder(w).Encode(liste)
}

func main() {
	http.HandleFunc("POST /anzeigen", posten)
	http.HandleFunc("GET /anzeigen", feed)
	http.Handle("GET /", http.FileServer(http.Dir("web")))
	http.Handle("GET /img/", http.FileServer(http.Dir("."))) // web/index.html laedt ../img/
	log.Println("http://localhost:8080")
	log.Fatal(http.ListenAndServe(":8080", nil))
}
