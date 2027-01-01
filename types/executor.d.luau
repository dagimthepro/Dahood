-- Type declarations for the executor globals this project reads, for
-- luau-lsp analysis only (not bundled). All of them are optional at runtime;
-- Shared/Utils/Env.luau checks each one before use.

declare function cloneref<T>(instance: T): T
declare function gethui(): Instance
declare function getgenv(): { [string]: any }
declare function writefile(path: string, content: string): ()
declare function readfile(path: string): string
declare function isfile(path: string): boolean
declare function isfolder(path: string): boolean
declare function makefolder(path: string): ()
declare function listfiles(path: string): { string }
declare function delfile(path: string): ()
declare function setclipboard(text: string): ()
declare function toclipboard(text: string): ()
declare function setfpscap(fps: number): ()
declare function getfpscap(): number
declare function getcustomasset(path: string): string
