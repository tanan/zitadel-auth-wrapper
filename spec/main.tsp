import "@typespec/http";
import "./session.tsp";

using Http;

@service(#{ title: "ZITADEL Session Service" })
namespace Zitadel.SessionV2;
