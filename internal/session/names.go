// Package session provides polecat session lifecycle management.
package session

import (
	"crypto/sha256"
	"fmt"
	"os"
	"path/filepath"
	"strings"
	"sync"
)

// Prefix is the common prefix for rig-level Gas Town tmux sessions.
const Prefix = "gt-"

// HQPrefix is the prefix for town-level services (Mayor, Deacon).
const HQPrefix = "hq-"

// townIdentifierCache caches town identifier lookups to avoid repeated hashing.
var townIdentifierCache = make(map[string]string)
var townIdentifierMu sync.Mutex

// getTownIdentifier returns a short hash identifier for a town root path.
// This ensures session names are unique across multiple Gas Town installations.
func getTownIdentifier(townRoot string) string {
	if townRoot == "" {
		return ""
	}
	
	// Normalize path (resolve symlinks, make absolute)
	absPath, err := filepath.Abs(townRoot)
	if err != nil {
		absPath = townRoot
	}
	
	// Check cache
	townIdentifierMu.Lock()
	defer townIdentifierMu.Unlock()
	if cached, ok := townIdentifierCache[absPath]; ok {
		return cached
	}
	
	// Generate hash (first 8 chars of SHA256)
	hash := sha256.Sum256([]byte(absPath))
	identifier := fmt.Sprintf("%x", hash[:4]) // 8 hex chars
	
	townIdentifierCache[absPath] = identifier
	return identifier
}

// MayorSessionName returns the session name for the Mayor agent.
// If townRoot is provided, includes town identifier to avoid collisions.
func MayorSessionName(townRoot ...string) string {
	if len(townRoot) > 0 && townRoot[0] != "" {
		identifier := getTownIdentifier(townRoot[0])
		if identifier != "" {
			return fmt.Sprintf("%s%s-mayor", HQPrefix, identifier)
		}
	}
	return HQPrefix + "mayor"
}

// DeaconSessionName returns the session name for the Deacon agent.
// If townRoot is provided, includes town identifier to avoid collisions.
func DeaconSessionName(townRoot ...string) string {
	if len(townRoot) > 0 && townRoot[0] != "" {
		identifier := getTownIdentifier(townRoot[0])
		if identifier != "" {
			return fmt.Sprintf("%s%s-deacon", HQPrefix, identifier)
		}
	}
	return HQPrefix + "deacon"
}

// WitnessSessionName returns the session name for a rig's Witness agent.
// If townRoot is provided, includes town identifier to avoid collisions.
func WitnessSessionName(rig string, townRoot ...string) string {
	if len(townRoot) > 0 && townRoot[0] != "" {
		identifier := getTownIdentifier(townRoot[0])
		if identifier != "" {
			return fmt.Sprintf("%s%s-%s-witness", Prefix, identifier, rig)
		}
	}
	return fmt.Sprintf("%s%s-witness", Prefix, rig)
}

// RefinerySessionName returns the session name for a rig's Refinery agent.
// If townRoot is provided, includes town identifier to avoid collisions.
func RefinerySessionName(rig string, townRoot ...string) string {
	if len(townRoot) > 0 && townRoot[0] != "" {
		identifier := getTownIdentifier(townRoot[0])
		if identifier != "" {
			return fmt.Sprintf("%s%s-%s-refinery", Prefix, identifier, rig)
		}
	}
	return fmt.Sprintf("%s%s-refinery", Prefix, rig)
}

// CrewSessionName returns the session name for a crew worker in a rig.
// If townRoot is provided, includes town identifier to avoid collisions.
func CrewSessionName(rig, name string, townRoot ...string) string {
	if len(townRoot) > 0 && townRoot[0] != "" {
		identifier := getTownIdentifier(townRoot[0])
		if identifier != "" {
			return fmt.Sprintf("%s%s-%s-crew-%s", Prefix, identifier, rig, name)
		}
	}
	return fmt.Sprintf("%s%s-crew-%s", Prefix, rig, name)
}

// PolecatSessionName returns the session name for a polecat in a rig.
// If townRoot is provided, includes town identifier to avoid collisions.
func PolecatSessionName(rig, name string, townRoot ...string) string {
	if len(townRoot) > 0 && townRoot[0] != "" {
		identifier := getTownIdentifier(townRoot[0])
		if identifier != "" {
			return fmt.Sprintf("%s%s-%s-%s", Prefix, identifier, rig, name)
		}
	}
	return fmt.Sprintf("%s%s-%s", Prefix, rig, name)
}

// PropulsionNudge generates the GUPP (Gas Town Universal Propulsion Principle) nudge.
// This is sent after the beacon to trigger autonomous work execution.
// The agent receives this as user input, triggering the propulsion principle:
// "If work is on your hook, YOU RUN IT."
func PropulsionNudge() string {
	return "Run `gt hook` to check your hook and begin work."
}

// PropulsionNudgeForRole generates a role-specific GUPP nudge.
// Different roles have different startup flows:
// - polecat/crew: Check hook for slung work
// - witness/refinery: Start patrol cycle
// - deacon: Start heartbeat patrol
// - mayor: Check mail for coordination work
//
// The workDir parameter is used to locate .runtime/session_id for including
// session ID in the message (for Claude Code /resume picker discovery).
func PropulsionNudgeForRole(role, workDir string) string {
	var msg string
	switch role {
	case "polecat", "crew":
		msg = PropulsionNudge()
	case "witness":
		msg = "Run `gt prime` to check patrol status and begin work."
	case "refinery":
		msg = "Run `gt prime` to check MQ status and begin patrol."
	case "deacon":
		msg = "Run `gt prime` to check patrol status and begin heartbeat cycle."
	case "mayor":
		msg = "Run `gt prime` to check mail and begin coordination."
	default:
		msg = PropulsionNudge()
	}

	// Append session ID if available (for /resume picker visibility)
	if sessionID := readSessionID(workDir); sessionID != "" {
		msg = fmt.Sprintf("%s [session:%s]", msg, sessionID)
	}
	return msg
}

// readSessionID reads the session ID from .runtime/session_id if it exists.
// Returns empty string if the file doesn't exist or can't be read.
func readSessionID(workDir string) string {
	if workDir == "" {
		return ""
	}
	sessionPath := filepath.Join(workDir, ".runtime", "session_id")
	data, err := os.ReadFile(sessionPath)
	if err != nil {
		return ""
	}
	return strings.TrimSpace(string(data))
}
