@roster:paintold
Feature: Color takes the live job when old jobs share its session

  Scenario: Color paints the live job and leaves the old jobs
    * > dude idol plum.wren color blue
      """
      plum
        ~plum.wren
      """
    * > jq . ~/.claude/jobs/5e7c0a10-0104-4000-8000-000000000104/state.json
      """
      {
        "name": "plum.wren",
        "sessionId": "5e7c0a10-0104-4000-8000-000000000104",
        "cwd": "/tmp/plum",
        "createdAt": "2030-01-02T00:00:00.000Z",
        "color": "blue"
      }
      """
    * > jq . ~/.claude/jobs/0ld0ld00/state.json
      """
      {
        "name": "plum.old",
        "sessionId": "5e7c0a10-0104-4000-8000-000000000104",
        "cwd": "/tmp/plum",
        "state": "stopped",
        "createdAt": "2030-01-01T00:00:00.000Z"
      }
      """
    * > jq . ~/.claude/jobs/0ld0ld01/state.json
      """
      {
        "name": "plum.old",
        "sessionId": "5e7c0a10-0104-4000-8000-000000000104",
        "cwd": "/tmp/plum",
        "state": "working",
        "createdAt": "2030-01-01T00:00:00.000Z"
      }
      """
    * > dude dom plum
      | plum.old |
