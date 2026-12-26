Feature: Twins lists the sessions that share a name and the strays

  @roster:doubled
  Scenario: Twins lists the sessions that share a name, and the strays
    * > dude twins
      """
      {
        "twins": [
          {
            "name": "plum.finch",
            "sessions": [
              {
                "name": "plum.finch",
                "sessionId": "5e7c0a10-0901-4000-8000-000000000901",
                "pid": 4901,
                "state": "idle",
                "status": "idle",
                "cwd": "~/plum",
                "startedAt": 1796000000901,
                "color": "red"
              },
              {
                "name": "plum.finch",
                "sessionId": "5e7c0a10-0902-4000-8000-000000000902",
                "pid": 4902,
                "state": "idle",
                "status": "idle",
                "cwd": "~/plum",
                "startedAt": 1796000000902,
                "color": null
              }
            ]
          }
        ],
        "strays": [
          {
            "name": "fig.lark",
            "sessionId": "5e7c0a10-0904-4000-8000-000000000904",
            "state": "idle",
            "cwd": "~/tmp/fig"
          }
        ]
      }
      """

  @roster:doubled @claude:none
  Scenario: With no claude on the path it says so
    * > dude twins
      | failed: claude is not on PATH |
