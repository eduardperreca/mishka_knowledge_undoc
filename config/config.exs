import Config

# Only for building and testing this package on its own: Mishka CMS Core needs
# a repo and an endpoint to compile, and a site's own config names them.
config :mishka_cms_core,
  repo: MishkaKnowledgeUndoc.Test.Repo,
  endpoint: MishkaKnowledgeUndoc.Test.Endpoint,
  host_app: :mishka_knowledge_undoc
