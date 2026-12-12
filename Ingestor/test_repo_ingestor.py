from Ingestor import repo_ingestor


class FakeGitHubIngestor:
    def download_repository_zip(self, github_url):
        return {
            "owner": "owner",
            "repo": "repo",
            "files": [
                {"path": "src/main/Main.java", "content": "package main;\nimport game.Game;\nimport java.util.List;\npublic class Main {}"},
                {"path": "src/game/Game.java", "content": "package game;\npublic class Game {}"},
                {"path": "src/geometry/Point.java", "content": "package geometry;\npublic class Point {}"},
            ],
        }

def test_ingest_repo_resolves_java_internal_imports_to_repo_relative_paths(monkeypatch):
    monkeypatch.setattr(repo_ingestor, "GitHubIngestor", FakeGitHubIngestor)

    result = repo_ingestor.ingest_repo("https://github.com/owner/repo")

    main_file = next(file for file in result["structure_json"]["files"] if file["path"] == "src/main/Main.java")
    assert main_file["imports"] == ["src/game/Game.java"]
    assert result["code_chunks_json"]
